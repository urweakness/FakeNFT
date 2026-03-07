//
//  ServerValidationManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Swifter
import Foundation

struct ServerValidationManager {
	enum Result {
		case valid(HttpRequest, String?)
		case invalid
	}
	let config: AppConfiguration
	let jwt: ServerJWTManager
	let user: (_ fromToken: String) -> ServerUser?
	let updateUser: (ServerUser, Bool) -> Void
	
	func validate(_ req: HttpRequest) -> Result {
		switch config {
		case .prod:
			_validate(req)
		case .debug:
			.valid(req, nil)
		}
	}
	
	private func _validate(_ req: HttpRequest) -> Result {
		guard
			let token = jwt.rawAccessToken(from: req.headers),
			let user = user(token),
			let userJWT = user.jwt,
			jwt.isValidFormat(token)
		else {
			return .invalid
		}
		
		guard
			jwt.tokenState(userJWT.refreshTokenExpiration) != .expired
		else { return .invalid }
		
		let jwtResult = jwt.updateTokensIfNeeded(
			from: userJWT,
			userId: user.id.uuidString
		)
		if jwtResult != user.jwt {
			let userUpdate = ServerUser(
				id: user.id,
				phoneNum: user.phoneNum,
				jwt: jwtResult,
				securityVersion: user.securityVersion,
				lastLoginAt: .now
			)
			let isDebug = req.path.contains("debug")
			updateUser(userUpdate, isDebug)
			
			let newToken = Constants.makeAPIKey(using: jwtResult.accessToken)
			return .valid(req, newToken)
		}
		
		return .valid(req, nil)
	}
}
