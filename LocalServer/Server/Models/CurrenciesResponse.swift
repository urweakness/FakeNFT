//
//  CurrenciesResponse.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//


struct CurrenciesResponse: RequestParsable {
	let itemsIDs: [String]
	let id: String
}