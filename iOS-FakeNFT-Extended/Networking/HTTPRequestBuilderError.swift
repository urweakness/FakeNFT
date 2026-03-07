//
//  HTTPRequestBuilderError.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 12.01.2026.
//

import Foundation

enum HTTPRequestBuilderError: Error {
	case invalidURL
	case encodeFailure(errorDescription: String)
	case unexpected(errorDescription: String)
}

struct HTTPRequestBuilder {
	let endpoint: Endpoint
	
	private let timeoutInterval: TimeInterval = 3
	private let baseURLString = "http://localhost:8080"
	private let apiVersion: String = "1"
	
	func build(with payload: Encodable? = nil, encoder: JSONEncoder) throws -> URLRequest {
		let absoluteURLString = "\(baseURLString)/v\(apiVersion)/\(endpoint.path)"
		
		guard let url = URL(string: absoluteURLString) else {
			throw HTTPRequestBuilderError .invalidURL
		}
		
		var request = URLRequest(
			url: url,
			cachePolicy: .reloadRevalidatingCacheData,
			timeoutInterval: timeoutInterval
		)
		
		request.addValue("", forHTTPHeaderField: "X-Auth-Token"); #warning("TODO: INSERT AUTH TOKEN")
		request.httpMethod = endpoint.httpMethod.rawValue
		
		do {
			if let payload {
				let encoded = try encoder.encode(payload)
				
				request.setValue("application/json", forHTTPHeaderField: "Content-Type")
				request.httpBody = encoded
			}
		} catch let error as EncodingError {
			throw HTTPRequestBuilderError.encodeFailure(errorDescription: error.localizedDescription)
		} catch {
			throw HTTPRequestBuilderError.unexpected(errorDescription: error.localizedDescription)
		}
		
		return request
	}
}
