//
//  OrderGetRepsonse.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 05.12.2025.
//

struct OrderResponse: Codable, Identifiable {
	let nftsIDs: [String]
	let id: String
}
