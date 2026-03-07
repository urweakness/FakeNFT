//
//  GetProfileRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 06.12.2025.
//

import Foundation

struct GetProfileRequest: NetworkRequestProtocol {
	let config: AppConfiguration
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getProfileProd
		case .debug:
			.getProfileDebug
		}
	}
}

struct UpdateProfileRequest: NetworkRequestProtocol {
	let payload: ProfileResponse
	let config: AppConfiguration
	
	var dto: (any Encodable)? { payload }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.updateProfileProd
		case .debug:
			.updateProfileDebug
		}
	}
}
