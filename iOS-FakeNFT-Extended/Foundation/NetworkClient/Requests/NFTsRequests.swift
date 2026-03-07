//
//  GetNFTsRequest.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 06.12.2025.
//

import Foundation

struct GetNFTByIDRequest: NetworkRequestProtocol {
	let id: String
	let config: AppConfiguration
	
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getNFTProd
		case .debug:
			.getNFTDebug
		}
	}
}

struct GetFavouritesIDsRequest: NetworkRequestProtocol {
	let config: AppConfiguration
	
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getFavoritesIDsProd
		case .debug:
			.getFavoritesIDsDebug
		}
	}
}

struct GetPurchasedIDsRequest: NetworkRequestProtocol {
	let config: AppConfiguration
	
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.getPurchasedIDsProd
		case .debug:
			.getPurchasedIDsDebug
		}
	}
}

struct PostFavoriteIDRequest: NetworkRequestProtocol {
	let id: String
	let config: AppConfiguration
	
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.addFavoriteIDProd
		case .debug:
			.addFavoriteIDDebug
		}
	}
}

struct RemoveFavoriteIDRequest: NetworkRequestProtocol {
	let id: String
	let config: AppConfiguration
	
	var dto: (any Encodable)? { RequestPayload(filterID: id) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.removeFavoriteIDProd
		case .debug:
			.removeFavoriteIDDebug
		}
	}
}

#warning("TODO: move to file")
struct OTPAuthorizationRequest: NetworkRequestProtocol {
	let otp: String
	let phoneNumber: String
	let requestId: String
	let config: AppConfiguration
	
	var dto: (any Encodable)? {
		OTPAuthorizationPaylaod(
			phoneNumber: phoneNumber,
			otp: otp,
			requestID: requestId
		)
	}
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.submitOTPProd
		case .debug:
			.submitOTPDebug
		}
	}
}

struct AuthorizationRequest: NetworkRequestProtocol {
	let phoneNumber: String
	let config: AppConfiguration
	
	var dto: (any Encodable)? {
		AuthorizationPayload(phoneNumber: phoneNumber)
	}
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.authorizeProd
		case .debug:
			.authorizeDebug
		}
	}
}

struct LogoutRequest: NetworkRequestProtocol {
	let accessToken: String
	let config: AppConfiguration
	
	var dto: (any Encodable)? { LogoutPayload(accessToken: accessToken) }
	var endpoint: Endpoint {
		switch config {
		case .prod:
			.logoutProd
		case .debug:
			.logoutDebug
		}
	}
}
