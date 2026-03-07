//
//  CurrencyContainer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//


struct CurrencyContainer: Codable, Identifiable, Hashable {
	let currency: CurrencyResponse
	let id: String
}