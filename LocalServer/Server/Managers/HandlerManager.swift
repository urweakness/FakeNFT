//
//  HandlerManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Swifter

struct HandlerManager {
	let handler: (HttpRequest, String?) -> HttpResponse
	let validationManager: ServerValidationManager
	
	private func protectedHandler(_ req: HttpRequest) -> HttpResponse {
		switch validationManager.validate(req) {
		case .invalid:
			return .unauthorized
		case .valid(let req, let newToken):
			return handler(req, newToken)
		}
	}
	
	func makeHandler(for endpoint: Endpoint) -> ((HttpRequest) -> HttpResponse) {
		if endpoint.needsProtection {
			return protectedHandler
		} else {
			return { handler($0, nil) }
		}
	}
}
