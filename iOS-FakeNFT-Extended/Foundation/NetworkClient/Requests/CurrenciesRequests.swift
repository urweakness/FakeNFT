//
//  GetCurrenciesRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 06.12.2025.
//

import Foundation

struct GetCurrenciesRequest: NetworkRequestProtocol {
	let payload: RequestPayload
	
	let config: AppConfiguration
	var dto: (any Encodable)? { payload }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getCurrencyProd
		case .debug:
			.getCurrencyDebug
		}
	}
}

struct GetCurrencyByIDRequest: NetworkRequestProtocol {
	let id: String
	
	let config: AppConfiguration
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getCurrencyProd
		case .debug:
			.getCurrencyDebug
		}
	}
}

struct SetCurrencyByIDRequest: NetworkRequestProtocol {
	let id: String
	
	let config: AppConfiguration
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.setPaymentCurrencyProd
		case .debug:
			.setPaymentCurrencyDebug
		}
	}
}
