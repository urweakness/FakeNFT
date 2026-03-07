//
//  ServerUser.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Foundation

struct ServerUser: Sendable, Identifiable, Codable {
	let id: UUID
	let phoneNum: String
	
	var jwt: JWTState?
	var requestID: String?
	var generatedOTP: String?
	
	var securityVersion = 1
	var lastLoginAt: Date?
}
