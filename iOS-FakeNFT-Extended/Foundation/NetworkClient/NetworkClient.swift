import Foundation
import os

enum NetworkClientError: Error {
    case httpStatusCode(Int)
    case urlRequestError(Error)
    case urlSessionError
    case parsingError
    case incorrectRequest(String)
}

protocol NetworkClient: Sendable {
	func send<R: NetworkRequestProtocol>(request: R) async throws -> Void
	func send<R: NetworkRequestProtocol>(request: R) async throws -> Data
	func send<T, R>(_ type: T.Type, request: R) async throws -> T where T : Decodable & Sendable, R : NetworkRequestProtocol
}

final class DefaultNetworkClient: Sendable {
	struct State: Sendable {
		let session: URLSession
		let decoder: JSONDecoder
		let encoder: JSONEncoder
	}
	
	private let state: OSAllocatedUnfairLock<State>
	
	init(sslDelegate: URLSessionDelegate? = nil) {
		let configuration = URLSessionConfiguration.default
		configuration.timeoutIntervalForRequest = 30
		configuration.waitsForConnectivity = true
		
		let session = URLSession(
			configuration: configuration,
			delegate: sslDelegate,
			delegateQueue: nil
		)
		
		state = .init(
			initialState: .init(
				session: session,
				decoder: Self.makeDecoder(),
				encoder: Self.makeEncoder()
			)
		)
	}
	
	static func makeDecoder() -> JSONDecoder {
		let decoder = JSONDecoder()
		decoder.dateDecodingStrategy = .iso8601
		return decoder
	}
	
	static func makeEncoder() -> JSONEncoder {
		let encoder = JSONEncoder()
		encoder.dateEncodingStrategy = .iso8601
		encoder.outputFormatting = .prettyPrinted
		return encoder
	}
}

// MARK: - DefaultNetworkClient Extensions

// --- internal methods ---
extension DefaultNetworkClient: NetworkClient {
	func send<R>(request: R) async throws -> Void where R : NetworkRequestProtocol {
		let _: Data = try await send(request: request)
	}

	func send<R>(request: R) async throws -> Data where R : NetworkRequestProtocol {
		let urlRequest = try create(request: request)
		
		let session = state.withLock(\.session)
		let (data, response) = try await session.data(for: urlRequest)
		
		guard let response = response as? HTTPURLResponse else {
			throw NetworkClientError.urlSessionError
		}
		guard 200 ..< 300 ~= response.statusCode else {
			throw NetworkClientError.httpStatusCode(response.statusCode)
		}
		return data
	}

	func send<T, R>(_ type: T.Type, request: R) async throws -> T where T : Decodable, T : Sendable, R : NetworkRequestProtocol {
		let data: Data = try await send(request: request)
		return try await parse(data: data)
	}
}

// --- private helpers ---
private extension DefaultNetworkClient {
	private func create<R: NetworkRequestProtocol>(request: R) throws -> URLRequest {
		let path = "http://localhost:8080/\(RequestConstants.version)/\(request.endpoint.path)"
		guard let url = URL(string: path) else {
			throw NetworkClientError.incorrectRequest("Empty endpoint")
		}

		var urlRequest = URLRequest(url: url)
		let method = request.endpoint.httpMethod
		urlRequest.httpMethod = method.rawValue
		
		if let dto = request.dto {
			if method == .GET {
				if let payload = dto as? RequestPayload {
					var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
					components?.queryItems = payload.dict.compactMap { key, value in
						guard let value else { return nil }
						return URLQueryItem(name: key, value: value)
					}
					
					if let finalURL = components?.url {
						urlRequest.url = finalURL
					}
					
//					urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
				} else {
					print("DefaultNetworkClient: Failed to cast dto to RequestPayload: \(dto)")
				}
			} else {
				let encoder = state.withLock(\.encoder)
				if let httpBody = try? encoder.encode(dto) {
					urlRequest.httpBody = httpBody
					urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
				} else {
					print("DefaultNetworkClient: Failed to encode dto: \(dto)")
				}
				
			}
		}
		
		urlRequest.addValue(RequestConstants.token, forHTTPHeaderField: "X-Practicum-Mobile-Token")
		return urlRequest
	}

	private func parse<T: Decodable>(data: Data) async throws -> T {
		do {
			let decoder = state.withLock(\.decoder)
			return try decoder.decode(T.self, from: data)
		} catch {
			print("DefaultNetworkClient: Decoding error: \(error.localizedDescription)")
			throw NetworkClientError.parsingError
		}
	}
}
