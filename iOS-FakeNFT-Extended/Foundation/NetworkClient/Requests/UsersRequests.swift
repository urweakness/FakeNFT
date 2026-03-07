//
//  GetUsersRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 06.12.2025.
//

import Foundation

struct GetUsersRequest: NetworkRequestProtocol {
	let payload: RequestPayload
	let config: AppConfiguration
	
	var dto: (any Encodable)? { payload }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getUserProd
		case .debug:
			.getUserDebug
		}
	}
}

struct GetUserByIDRequest: NetworkRequestProtocol {
	let id: String
	let config: AppConfiguration
	
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getUserProd
		case .debug:
			.getUserDebug
		}
	}
}
