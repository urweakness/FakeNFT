//
//  GetCollectionRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 06.12.2025.
//

import Foundation

struct GetCollectionsIDsRequest: NetworkRequestProtocol {
	let payload: RequestPayload
	
	let config: AppConfiguration
	var dto: (any Encodable)? { payload }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getCollectionProd
		case .debug:
			.getCollectionDebug
		}
	}
}

struct GetCollectionByIDRequest: NetworkRequestProtocol {
	let id: String
	
	let config: AppConfiguration
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getCollectionProd
		case .debug:
			.getCollectionDebug
		}
	}
}
