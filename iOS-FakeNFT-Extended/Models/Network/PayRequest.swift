//
//  PayRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

struct PayRequest: NetworkRequestProtocol {
	let payload: PaymentConfirmPayload // Query
	let config: AppConfiguration
	var dto: (any Encodable)? { payload }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.payProd
		case .debug:
			.payDebug
		}
	}
}
