//
//  TokenizeRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

struct TokenizeRequest: NetworkRequestProtocol {
	let payload: CardDetails
	let config: AppConfiguration
	var dto: (any Encodable)? { payload }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.tokenizeProd
		case .debug:
			.tokenizeDebug
		}
	}
}
