//
//  WalletResponse.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 05.12.2025.
//

import Foundation

struct CurrencyResponse: RequestParsable, Hashable {
	let fullName: String
	let shortName: String
	let imageURLString: String
	let id: String
	
	static var mock: Self {
		.init(
			fullName: "Bitcoin",
			shortName: "BTC",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Bitcoin_(BTC).png",
			id: UUID().uuidString
		)
	}
}
