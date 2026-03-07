//
//  File.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Swifter
import Foundation

extension HttpResponse {
	static func json<T: Encodable>(_ model: T, newToken: String? = nil, encoder: JSONEncoder) -> HttpResponse {
		do {
			let data = try encoder.encode(model)
			var headers = ["Content-Type": "application/json"]
			if let newToken {
				headers.updateValue(newToken, forKey: Constants.apiNewKey)
			}
			
			return .raw(200, "OK", headers, { writer in
				try writer.write(data)
			})
		} catch {
			return .internalFailure(newToken, reason: "Internal Server Error")
		}
	}
}

extension HttpRequest {
	private var queryDict: [String: String] {
		Dictionary(queryParams, uniquingKeysWith: { first, _ in first })
	}
	
	func buildRequestPayload() -> RequestPayload {
		let params = queryDict
		
		let pagination: PaginationPayload? = {
			if let page = Int(params[QueryField.page.rawValue] ?? ""),
			   let size = Int(params[QueryField.size.rawValue] ?? "") {
				return .init(page: page, size: size)
			} else {
				return nil
			}
		}()
		
		let sortingQueryValue = params[QueryField.sorting.rawValue]
		let filterID = params[QueryField.id.rawValue]
		
		return .init(
			pagination: pagination,
			sortingQueryValue: sortingQueryValue,
			filterID: filterID
		)
	}
}

extension HttpResponse {
	private static func makeHeaders(with token: String?) -> [String: String] {
		var headers = ["Content-Type": "application/json"]
		if let token {
			headers.updateValue(
				Constants.makeAPIKey(using: token),
				forKey: Constants.apiNewKey
			)
		}
		return headers
	}
	
	static func noContent(_ newToken: String? = nil) -> Self {
		.raw(
			204,
			"No Content",
			makeHeaders(with: newToken),
			nil
		)
	}
	static func unexpectedJSON(_ newToken: String? = nil) -> Self {
		.raw(
			400,
			"Bad Request, Invalid JSON Format",
			makeHeaders(with: newToken),
			nil
		)
	}
	
	static func notFound(_ newToken: String? = nil) -> Self {
		.raw(
			404,
			"Not Found",
			makeHeaders(with: newToken),
			nil
		)
	}
	
	static func internalFailure(_ newToken: String? = nil, reason: String) -> Self {
		.raw(
			500,
			reason,
			makeHeaders(with: newToken),
			nil
		)
	}
}
