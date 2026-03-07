//
//  MockStorage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 13.01.2026.
//

import Foundation

enum MockPersistenceKeys {
	static let likes = "mock_server_likes_ids"
	static let cart = "mock_server_cart_ids"
	static let purchased = "mock_server_purchased_ids"
}

// MARK: - Mock
let collectionsIDs = (0..<12).map { "collection_\($0)" }
let nftsIDs = (0..<60).map { "nft_\($0)" }
let usersIDs = (0..<60).map { "user_\($0)" }

extension String {
	var ISO8601Date: Date {
		ISO8601DateFormatter().date(from: self) ?? .now
	}
}
