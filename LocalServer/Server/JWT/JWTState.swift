//
//  JWTState.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Foundation

struct JWTState: Sendable, Equatable, Codable {
	var accessToken: String
	var accessTokenExpiration: Date
	
	var refreshToken: String
	var refreshTokenExpiration: Date
}
