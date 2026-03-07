//
//  GetCollectionRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 03.12.2025.
//


import Foundation

struct GetOrderRequest: NetworkRequestProtocol {
	
	let config: AppConfiguration
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getCartProd
		case .debug:
			.getCartDebug
		}
	}
}

struct PostNFTIDToOrderRequest: NetworkRequestProtocol {
	let id: String
	
	let config: AppConfiguration
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.addOrderNFTIDProd
		case .debug:
			.addOrderNFTIDDebug
		}
	}
}

struct RemoveNFTIDFromOrderRequest: NetworkRequestProtocol {
	let id: String
	
	let config: AppConfiguration
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.removeOrderNFTIDProd
		case .debug:
			.removeOrderNFTIDDebug
		}
	}
}
