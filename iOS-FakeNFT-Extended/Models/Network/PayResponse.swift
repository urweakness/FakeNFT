//
//  PayResponse.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//


struct PayResponse: Codable, Identifiable {
	let transactionHash: String
	let orderID: String
	let id: String
}