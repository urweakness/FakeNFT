//
//  CurrenciesStorage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

import Foundation

struct CurrenciesStorage: @unchecked Sendable {
	private(set) var currenciesResponse = _currenciesResponseMock
	private(set) var currencies = _currenciesMock
}

fileprivate var _currenciesResponseMock: CurrenciesResponse {
	.init(
		itemsIDs: [
			"currency_shiba_inu",
			"currency_cardano",
			"currency_tether",
			"currency_apeCoin",
			"currency_solana",
			"currency_bitcoin",
			"currency_dogecoin",
			"currency_etherum"
		],
		id: UUID().uuidString
	)
}

fileprivate var _currenciesMock: [CurrencyResponse] {
	[
		.init(
			fullName: "Shiba_Inu",
			shortName: "SHIB",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Shiba_Inu_(SHIB).png",
			id: _currenciesResponseMock.itemsIDs[0]
		),
		.init(
			fullName: "Cardano",
			shortName: "ADA",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Cardano_(ADA).png",
			id: _currenciesResponseMock.itemsIDs[1]
		),
		.init(
			fullName: "Tether",
			shortName: "USDT",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Tether_(USDT).png",
			id: _currenciesResponseMock.itemsIDs[2]
		),
		.init(
			fullName: "ApeCoin",
			shortName: "APE",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/ApeCoin_(APE).png",
			id: _currenciesResponseMock.itemsIDs[3]
		),
		.init(
			fullName: "Solana",
			shortName: "SOL",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Solana_(SOL).png",
			id: _currenciesResponseMock.itemsIDs[4]
		),
		.init(
			fullName: "Bitcoin",
			shortName: "BTC",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Bitcoin_(BTC).png",
			id: _currenciesResponseMock.itemsIDs[5]
		),
		.init(
			fullName: "Dogecoin",
			shortName: "USDT",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Dogecoin_(DOGE).png",
			id: _currenciesResponseMock.itemsIDs[6]
		),
		.init(
			fullName: "Ethereum",
			shortName: "ETH",
			imageURLString: "https://code.s3.yandex.net/Mobile/iOS/Currencies/Ethereum_(ETH).png",
			id: _currenciesResponseMock.itemsIDs[7]
		),
	]
}
