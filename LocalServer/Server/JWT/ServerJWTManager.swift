//
//  ServerJWTManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Foundation
import CryptoKit

fileprivate struct JWTTokenGenerator {
	private struct JWTClaims: Codable {
		let sub: String        // Пользователь ID
		let iat: Int           // Время выдачи
		let exp: Int           // Время истечения
		let iss: String?       // Issuer (сервер)
		let aud: String?       // Audience (клиент)
	}
	
	let userId: String
	let secret: String
	let expiresIn: Date
	
	
	func make() throws -> String {
		// 1. HEADER
		let header = ["alg": "HS256", "typ": "JWT"]
		let headerJson = try JSONSerialization.data(withJSONObject: header)
		let headerBase64 = headerJson.base64UrlEncodedString
		
		// 2. PAYLOAD
		let now = Int(Date().timeIntervalSince1970)
		let claims = JWTClaims(
			sub: userId,
			iat: now,
			exp: now + Int(expiresIn.timeIntervalSince1970),
			iss: "FakeNFT.com",
			aud: "x-mobile-fakeNFT"
		)
		let payloadJson = try! JSONEncoder().encode(claims)
		let payloadBase64 = payloadJson.base64UrlEncodedString
		
		// 3. SIGNATURE
		let signingInput = "\(headerBase64).\(payloadBase64)"
		let key = SymmetricKey(data: Data(secret.utf8))
		let signature = HMAC<SHA256>.authenticationCode(for: Data(signingInput.utf8), using: key)
		let signatureBase64 = Data(signature).base64UrlEncodedString
		
		// 4. FINAL TOKEN
		return "\(headerBase64).\(payloadBase64).\(signatureBase64)"
	}
}

// MARK: - Base64Url helpers
fileprivate extension Data {
	var base64UrlEncodedString: String {
		let base64 = base64EncodedString()
		return base64
			.replacingOccurrences(of: "+", with: "-")
			.replacingOccurrences(of: "/", with: "_")
			.replacingOccurrences(of: "=", with: "")
			.trimmingCharacters(in: .whitespaces)
	}
}

final class ServerJWTManager: Sendable {
	enum TokenState {
		case expired
		case valid
		case needsRefresh
	}
	
	private let redZone: TimeInterval = 300
	private let proactiveZone: TimeInterval = 3_600
	private let accessRefresh: TimeInterval = 3_600
	private let accessExp: TimeInterval = 60 * 60 * 4
	private let refreshExp: TimeInterval = 60 * 60 * 24 * 90
	
	func tokenState(_ exp: Date?) -> TokenState {
		guard let exp else { return .expired }
		
		if exp.timeIntervalSinceNow < redZone {
			return .expired
		} else if exp.timeIntervalSinceNow < proactiveZone {
			return .needsRefresh
		} else {
			return .valid
		}
	}
	
	func generate(by userId: String) throws -> JWTState {
		let accessExp = Date.now.addingTimeInterval(accessExp)
		let refreshExp = Date.now.addingTimeInterval(refreshExp)
		let accessToken = try JWTTokenGenerator(
			userId: userId,
			secret: Constants.accessSecret,
			expiresIn: accessExp
		).make()
		let refreshToken = try JWTTokenGenerator(
			userId: userId,
			secret: Constants.refreshSecret,
			expiresIn: refreshExp
		).make()
		
		return JWTState(
			accessToken: accessToken,
			accessTokenExpiration: accessExp,
			refreshToken: refreshToken,
			refreshTokenExpiration: refreshExp
		)
	}
	
	func updateTokensIfNeeded(from jwt: JWTState, userId: String) -> JWTState {
		let accessState = tokenState(jwt.accessTokenExpiration)
		
		let accessToken: String
		let accessExp: Date
		
		if [.expired, .needsRefresh].contains(accessState) {
			do {
				let newState = try generate(by: userId)
				accessToken = newState.accessToken
				accessExp = newState.accessTokenExpiration
			} catch {
				print("Failed to generate new JWT state")
				accessToken = jwt.accessToken
				accessExp = jwt.accessTokenExpiration
			}
		} else {
			accessToken = jwt.accessToken
			accessExp = jwt.accessTokenExpiration
		}
		
		return .init(
			accessToken: accessToken,
			accessTokenExpiration: accessExp,
			refreshToken: jwt.refreshToken,
			refreshTokenExpiration: jwt.refreshTokenExpiration
		)
	}
	
	func rawAccessToken(from headers: [String: String]) -> String? {
		guard
			let header = headers[Constants.apiKey],
			header.hasPrefix("Bearer "),
			let token = header.split(separator: " ").last,
			!token.isEmpty
		else { return nil }
		
		return String(token)
	}
	
	func isValidFormat(_ token: String) -> Bool {
		let parts = token.split(separator: ".")
		guard parts.count == 3 else { return false }
		
		// Конвертируем base64Url → base64
		let headerBase64Url = String(parts[0])
		let headerBase64 = headerBase64Url
			.replacingOccurrences(of: "-", with: "+")
			.replacingOccurrences(of: "_", with: "/")
			.padding(toLength: ((headerBase64Url.count + 3) / 4) * 4,
					withPad: "=", startingAt: 0)
		
		guard let headerData = Data(base64Encoded: headerBase64),
			  let header = try? JSONSerialization.jsonObject(with: headerData) as? [String: Any],
			  header["alg"] as? String == "HS256"
		else { return false }
		
		return true
	}

}
