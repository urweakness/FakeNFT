//
//  Model.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 27.01.2026.
//

struct AuthorizationPayload: Codable, Sendable {
	let phoneNumber: String
}
struct AuthorizationResponse: Codable, Sendable {
	let phoneNumber: String
	let requestID: String
}
struct OTPAuthorizationPaylaod: Codable, Sendable {
	let phoneNumber: String
	let otp: String
	let requestID: String
}
struct OTPAuthorizationResponse: Codable, Sendable {
	let phoneNumber: String
	let accessToken: String
	let refreshToken: String
}
struct LogoutPayload: Codable, Sendable {
	let accessToken: String
}
