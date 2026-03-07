//
//  NFTStorage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

import Foundation

struct ItemID: RequestParsable, Hashable {
	let value: String
	var id: String { value }
}

final class NFTStorage: @unchecked Sendable {
	private(set) var nfts = _nftsMock
	private(set) var favourites = [ItemID]()
	private(set) var purchased = [ItemID]()
	
	func addFavourite(_ nftID: String) {
		guard !favourites.contains(where: { $0.value == nftID }) else { return }
		favourites.append(.init(value: nftID))
		UserDefaults.standard.set(favourites.map(\.value), forKey: MockPersistenceKeys.likes)
	}
	
	func removeFavourite(_ nftID: String) {
		guard favourites.contains(where: { $0.value == nftID }) else { return }
		favourites.removeAll(where: { $0.value == nftID })
		UserDefaults.standard.set(favourites.map(\.value), forKey: MockPersistenceKeys.likes)
	}
	
	func addPurchases(_ nftIDs: [String]) {
		let trimmed = Array(Set(nftIDs))
		purchased.append(contentsOf: trimmed.map { .init(value: $0) })
		UserDefaults.standard.set(favourites.map(\.value), forKey: MockPersistenceKeys.purchased)
	}
	
	func onSuccessPayment(order: OrderResponse) {
		let new = Set(order.nftsIDs)
		let old = Set(purchased.map(\.value))
		let applying = old.union(new)
		purchased = applying.map { .init(value: $0) }
		
		UserDefaults.standard.set(purchased.map(\.value), forKey: MockPersistenceKeys.purchased)
	}
	
	func restoreFromBackup() {
		let savedLikes = UserDefaults.standard.stringArray(forKey: MockPersistenceKeys.likes) ?? []
		let savedPurchased = UserDefaults.standard.stringArray(forKey: MockPersistenceKeys.purchased) ?? []
		
		favourites.append(contentsOf: savedLikes.map { .init(value: $0) })
		purchased.append(contentsOf: savedPurchased.map { .init(value: $0) })
	}
}

fileprivate var _nftsMock: [NFTResponse] {
	[
		.init(
			createdAt: "2023-06-28T12:16:02.017Z[GMT]".ISO8601Date,
			name: "eros neque himenaeos",
			imagesURLsStrings: [
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Stella/1.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Stella/2.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Stella/3.png"
			],
			rating: 1,
			description: "labores non legimus facilisis habitasse patrioque",
			price: 37.49,
			authorID: usersIDs[0],
			id: nftsIDs[0]
		),
		.init(
			createdAt: "2023-10-30T03:16:40.675Z[GMT]".ISO8601Date,
			name: "venenatis aliquid cursus",
			imagesURLsStrings: [
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Charlie/1.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Charlie/2.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Charlie/3.png"
			],
			rating: 1,
			description: "urbanitas hendrerit a interdum decore a appareat dictumst aptent",
			price: 49.23,
			authorID: usersIDs[0],
			id: nftsIDs[1]
		),
		.init(
			createdAt: "2023-07-29T03:54:50.756Z[GMT]".ISO8601Date,
			name: "mnesarchum ea",
			imagesURLsStrings: [
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Salena/1.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Salena/2.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Salena/3.png"
			],
			rating: 1,
			description: "petentium persequeris movet cubilia aliquam arcu",
			price: 18.25,
			authorID: usersIDs[0],
			id: nftsIDs[2]
		),
		.init(
			createdAt: "2023-11-04T15:32:18.586Z[GMT]".ISO8601Date,
			name: "reque iusto",
			imagesURLsStrings: [
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Flower/1.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Flower/2.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Flower/3.png"
			],
			rating: 1,
			description: "similique volumus eloquentiam efficitur tempus potenti reformidans magnis",
			price: 31.75,
			authorID: usersIDs[1],
			id: nftsIDs[3]
		),
		.init(
			createdAt: "2023-07-05T20:41:18.758Z[GMT]".ISO8601Date,
			name: "mus nascetur",
			imagesURLsStrings: [
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Green/Melissa/1.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Green/Melissa/2.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Green/Melissa/3.png"
			],
			rating: 1,
			description: "fabellas vituperata sumo nisi perpetua principes noluisse posuere",
			price: 9.95,
			authorID: usersIDs[1],
			id: nftsIDs[4]
		),
		.init(
			createdAt: "2023-09-14T21:34:29.004Z[GMT]".ISO8601Date,
			name: "graecis pro moderatius",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Jerry/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Jerry/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Jerry/3.png"],
			rating: 1,
			description: "tation facilis platonem doming postea mentitum molestiae pro",
			price: 25.37,
			authorID: usersIDs[1],
			id: nftsIDs[5]
		),
		.init(
			createdAt: "2023-10-17T20:49:22.649Z[GMT]".ISO8601Date,
			name: "nominavi dicta bibendum",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Corbin/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Corbin/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Corbin/3.png"],
			rating: 1,
			description: "offendit interpretaris parturient an porta quot",
			price: 9.75,
			authorID: usersIDs[1],
			id: nftsIDs[6]
		),
		.init(
			createdAt: "2023-09-06T00:53:53.9Z[GMT]".ISO8601Date,
			name: "aptent an",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Chip/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Chip/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Chip/3.png"],
			rating: 1,
			description: "bibendum molestiae ultrices montes veri senectus",
			price: 21.71,
			authorID: usersIDs[1],
			id: nftsIDs[7]
		),
		.init(
			createdAt: "2023-08-24T12:02:49.691Z[GMT]".ISO8601Date,
			name: "legere vituperata",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Ruby/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Ruby/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Ruby/3.png"],
			rating: 1,
			description: "alia hendrerit antiopam hinc singulis vel nonumes repudiare electram",
			price: 31.26,
			authorID: usersIDs[1],
			id: nftsIDs[8]
		),
		.init(
			createdAt: "2023-07-03T05:37:25.031Z[GMT]".ISO8601Date,
			name: "magna finibus feugiat",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Arlena/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Arlena/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Arlena/3.png"],
			rating: 1,
			description: "singulis venenatis dicam saperet auctor propriae enim varius mauris",
			price: 26.79,
			authorID: usersIDs[1],
			id: nftsIDs[9]
		),
		.init(
			createdAt: "2023-08-10T15:15:03.689Z[GMT]".ISO8601Date,
			name: "habitasse no",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Green/Lina/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Green/Lina/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Green/Lina/3.png"],
			rating: 1,
			description: "assueverit praesent referrentur venenatis ocurreret latine qui alia",
			price: 8.4,
			authorID: usersIDs[1],
			id: nftsIDs[10]
		),
		.init(
			createdAt: "2023-07-12T11:23:32.841Z[GMT]".ISO8601Date,
			name: "repudiandae aeque falli",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Breena/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Breena/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Breena/3.png"],
			rating: 1,
			description: "eius reque aliquam prodesset vivamus",
			price: 40.35,
			authorID: usersIDs[1],
			id: nftsIDs[11]
		),
		.init(
			createdAt: "2023-06-28T09:29:26.857Z[GMT]".ISO8601Date,
			name: "donec dictumst",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Salena/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Salena/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Salena/3.png"],
			rating: 1,
			description: "voluptaria erat consetetur id delenit interpretaris condimentum scelerisque adolescens",
			price: 30.63,
			authorID: usersIDs[2],
			id: nftsIDs[12]
		),
		.init(
			createdAt: "2023-10-14T07:43:13.948Z[GMT]".ISO8601Date,
			name: "aliquip constituto",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Whisper/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Whisper/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Whisper/3.png"],
			rating: 1,
			description: "epicuri appetere vituperatoribus maximus porttitor",
			price: 42.31,
			authorID: usersIDs[2],
			id: nftsIDs[13]
		),
		.init(
			createdAt: "2023-06-29T07:16:22.207Z[GMT]".ISO8601Date,
			name: "eget eirmod assueverit",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Toast/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Toast/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Toast/3.png"],
			rating: 1,
			description: "harum nostra aliquet vix turpis",
			price: 22.64,
			authorID: usersIDs[2],
			id: nftsIDs[14]
		),
		.init(
			createdAt: "2023-07-14T09:56:02.518Z[GMT]".ISO8601Date,
			name: "cetero possit offendit",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Dingo/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Dingo/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Dingo/3.png"],
			rating: 1,
			description: "nulla faucibus dolorum melius curae",
			price: 38.02,
			authorID: usersIDs[2],
			id: nftsIDs[15]
		),
		.init(
			createdAt: "2023-07-19T20:01:52.851Z[GMT]".ISO8601Date,
			name: "nisl platonem",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Tucker/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Tucker/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Tucker/3.png"],
			rating: 1,
			description: "natum consetetur pericula nibh persequeris indoctum felis",
			price: 48.45,
			authorID: usersIDs[2],
			id: nftsIDs[16]
		),
		.init(
			createdAt: "2023-05-26T11:51:08.152Z[GMT]".ISO8601Date,
			name: "tacimates maiestatis",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Lucy/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Lucy/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Lucy/3.png"],
			rating: 1,
			description: "nascetur varius consectetuer eos ignota adipiscing fugit habemus",
			price: 28.45,
			authorID: usersIDs[2],
			id: nftsIDs[17]
		),
		.init(
			createdAt: "2023-07-04T20:53:17.492Z[GMT]".ISO8601Date,
			name: "dictumst graeci mediocrem",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Devin/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Devin/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Devin/3.png"],
			rating: 1,
			description: "tantas proin tristique offendit sanctus hendrerit tempus vehicula",
			price: 30.53,
			authorID: usersIDs[3],
			id: nftsIDs[18]
		),
		.init(
			createdAt: "2023-07-25T13:37:43.885Z[GMT]".ISO8601Date,
			name: "postulant prompta morbi",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Lanka/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Lanka/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Lanka/3.png"],
			rating: 1,
			description: "feugiat natoque conceptam mollis neglegentur vero legimus litora",
			price: 10.13,
			authorID: usersIDs[3],
			id: nftsIDs[19]
		),
		.init(
			createdAt: "2023-08-08T12:10:55.348Z[GMT]".ISO8601Date,
			name: "sociis dignissim",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Rufus/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Rufus/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Rufus/3.png"],
			rating: 1,
			description: "lobortis invidunt morbi ad mea equidem",
			price: 10.67,
			authorID: usersIDs[3],
			id: nftsIDs[20]
		),
		.init(
			createdAt: "2023-08-04T07:31:20.287Z[GMT]".ISO8601Date,
			name: "ullamcorper voluptatum",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Iggy/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Iggy/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Iggy/3.png"],
			rating: 1,
			description: "persecuti elementum euismod salutatus interpretaris cursus omittam homero",
			price: 37.28,
			authorID: usersIDs[5],
			id: nftsIDs[21]
		),
		.init(
			createdAt: "2023-09-05T00:53:45.546Z[GMT]".ISO8601Date,
			name: "iudicabit qualisque cras",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Elliot/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Elliot/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Elliot/3.png"],
			rating: 1,
			description: "fabulas ex animal rutrum populo vitae laoreet lobortis pellentesque",
			price: 49.24,
			authorID: usersIDs[5],
			id: nftsIDs[22]
		),
		.init(
			createdAt: "2023-05-21T12:49:21.959Z[GMT]".ISO8601Date,
			name: "phasellus maecenas",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Diana/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Diana/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Diana/3.png"],
			rating: 1,
			description: "maecenas malorum vocent partiendo postea nibh",
			price: 0.95,
			authorID: usersIDs[5],
			id: nftsIDs[23]
		),
		.init(
			createdAt: "2023-10-25T01:33:58.566Z[GMT]".ISO8601Date,
			name: "gloriatur qualisque rhoncus",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Milo/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Milo/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Milo/3.png"],
			rating: 1,
			description: "odio mandamus sonet sociosqu omittantur posse moderatius ultrices assueverit",
			price: 1.82,
			authorID: usersIDs[5],
			id: nftsIDs[24]
		),
		.init(
			createdAt: "2023-11-13T22:09:56.357Z[GMT]".ISO8601Date,
			name: "lacinia laoreet elaboraret",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Grace/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Grace/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Grace/3.png"],
			rating: 1,
			description: "constituam comprehensam vim pulvinar laoreet tantas ei putent",
			price: 0.84,
			authorID: usersIDs[5],
			id: nftsIDs[25]
		),
		.init(
			createdAt: "2023-08-18T11:51:13.582Z[GMT]".ISO8601Date,
			name: "recteque condimentum nullam",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Pumpkin/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Pumpkin/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Pumpkin/3.png"],
			rating: 1,
			description: "dicta graeco vituperata purus regione natum explicari contentiones",
			price: 44.86,
			authorID: usersIDs[5],
			id: nftsIDs[26]
		),
		.init(
			createdAt: "2023-05-30T07:45:57.099Z[GMT]".ISO8601Date,
			name: "movet falli",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Larson/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Larson/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Larson/3.png"],
			rating: 1,
			description: "detraxit ornare magna putent voluptaria error iuvaret saepe",
			price: 14.33,
			authorID: usersIDs[5],
			id: nftsIDs[27]
		),
		.init(
			createdAt: "2023-10-13T05:24:03.712Z[GMT]".ISO8601Date,
			name: "pharetra tacimates per",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Tater/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Tater/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Tater/3.png"],
			rating: 1,
			description: "dolorem legere lorem sumo impetus erroribus putent falli",
			price: 39.23,
			authorID: usersIDs[5],
			id: nftsIDs[28]
		),
		.init(
			createdAt: "2023-10-09T17:41:58.77Z[GMT]".ISO8601Date,
			name: "latine duis homero",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Calder/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Calder/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Calder/3.png"],
			rating: 1,
			description: "splendide placerat ponderum eget tempor",
			price: 21.27,
			authorID: usersIDs[5],
			id: nftsIDs[29]
		),
		.init(
			createdAt: "2023-10-13T18:06:29.924Z[GMT]".ISO8601Date,
			name: "tacimates blandit",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Buster/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Buster/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Buster/3.png"],
			rating: 1,
			description: "ferri sociosqu melius legere delectus laudem risus indoctum dicit",
			price: 35.29,
			authorID: usersIDs[5],
			id: nftsIDs[30]
		),
		.init(
			createdAt: "2023-09-19T08:58:01.417Z[GMT]".ISO8601Date,
			name: "morbi vel habeo",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Biscuit/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Biscuit/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Biscuit/3.png"],
			rating: 1,
			description: "affert moderatius eloquentiam magna tellus scripserit",
			price: 21.63,
			authorID: usersIDs[5],
			id: nftsIDs[31]
		),
		.init(
			createdAt: "2023-07-04T07:18:35.585Z[GMT]".ISO8601Date,
			name: "vituperata quem sadipscing",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Nala/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Nala/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Nala/3.png"],
			rating: 1,
			description: "iudicabit no dolorum verear veritus dapibus natum",
			price: 40.52,
			authorID: usersIDs[5],
			id: nftsIDs[32]
		),
		.init(
			createdAt: "2023-07-30T16:18:00.095Z[GMT]".ISO8601Date,
			name: "vulputate quidam",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Oscar/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Oscar/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Oscar/3.png"],
			rating: 1,
			description: "his esse labores euripidis dicit animal liber sententiae suspendisse",
			price: 18.4,
			authorID: usersIDs[5],
			id: nftsIDs[33]
		),
		.init(
			createdAt: "2023-11-08T16:55:48.221Z[GMT]".ISO8601Date,
			name: "petentium tortor",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Biscuit/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Biscuit/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Biscuit/3.png"],
			rating: 1,
			description: "sadipscing ridiculus sonet repudiare verterem ex consetetur",
			price: 40.13,
			authorID: usersIDs[5],
			id: nftsIDs[34]
		),
		.init(
			createdAt: "2023-06-08T05:52:06.646Z[GMT]".ISO8601Date,
			name: "mutat nisl",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Nacho/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Nacho/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Nacho/3.png"],
			rating: 1,
			description: "animal solet pharetra perpetua usu alienum",
			price: 43.53,
			authorID: usersIDs[5],
			id: nftsIDs[35]
		),
		.init(
			createdAt: "2023-06-13T09:59:28.425Z[GMT]".ISO8601Date,
			name: "usu omittantur voluptatum",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Penny/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Penny/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Penny/3.png"],
			rating: 1,
			description: "agam dicant referrentur facilisi interpretaris",
			price: 23.02,
			authorID: usersIDs[5],
			id: nftsIDs[36]
		),
		.init(
			createdAt: "2023-10-07T15:55:58.549Z[GMT]".ISO8601Date,
			name: "habitant curabitur vidisse",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Loki/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Loki/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Loki/3.png"],
			rating: 1,
			description: "tacimates prompta suspendisse scelerisque qui iisque",
			price: 28.51,
			authorID: usersIDs[5],
			id: nftsIDs[37]
		),
		.init(
			createdAt: "2023-10-04T16:29:26.011Z[GMT]".ISO8601Date,
			name: "tritani ocurreret honestatis",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Bonnie/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Bonnie/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Bonnie/3.png"],
			rating: 1,
			description: "saepe patrioque recteque doming fabellas harum libero",
			price: 21.0,
			authorID: usersIDs[5],
			id: nftsIDs[38]
		),
		.init(
			createdAt: "2023-08-12T05:55:23.445Z[GMT]".ISO8601Date,
			name: "tempus quo",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Bitsy/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Bitsy/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Brown/Bitsy/3.png"],
			rating: 1,
			description: "persius dictumst sit dui sagittis solum primis perpetua",
			price: 40.48,
			authorID: usersIDs[5],
			id: nftsIDs[39]
		),
		.init(
			createdAt: "2023-07-11T05:27:40.359Z[GMT]".ISO8601Date,
			name: "meliore theophrastus tractatos",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Clover/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Clover/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Blue/Clover/3.png"],
			rating: 2,
			description: "eos habeo percipit duis malesuada",
			price: 11.14,
			authorID: usersIDs[5],
			id: nftsIDs[40]
		),
		.init(
			createdAt: "2023-06-20T20:42:38.748Z[GMT]".ISO8601Date,
			name: "lacus auctor tacimates",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Cashew/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Cashew/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Cashew/3.png"],
			rating: 2,
			description: "proin error in eirmod laoreet quidam",
			price: 26.71,
			authorID: usersIDs[7],
			id: nftsIDs[41]
		),
		.init(
			createdAt: "2023-08-20T05:02:45.672Z[GMT]".ISO8601Date,
			name: "in gloriatur oratio",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Butter/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Butter/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Butter/3.png"],
			rating: 2,
			description: "praesent numquam commodo singulis labores dolor intellegat an orci",
			price: 25.42,
			authorID: usersIDs[7],
			id: nftsIDs[42]
		),
		.init(
			createdAt: "2023-07-16T12:47:06.33Z[GMT]".ISO8601Date,
			name: "referrentur tempor",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Winnie/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Winnie/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Winnie/3.png"],
			rating: 2,
			description: "consequat definitionem doming his senectus",
			price: 32.31,
			authorID: usersIDs[7],
			id: nftsIDs[43]
		),
		.init(
			createdAt: "2023-10-25T05:36:25.64Z[GMT]".ISO8601Date,
			name: "netus vivendo delectus",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Oreo/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Oreo/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Oreo/3.png"],
			rating: 2,
			description: "definiebas detraxit luctus reque nam adolescens sententiae suavitate",
			price: 13.61,
			authorID: usersIDs[7],
			id: nftsIDs[44]
		),
		.init(
			createdAt: "2023-11-05T03:11:10.168Z[GMT]".ISO8601Date,
			name: "ei hac",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/White/Paddy/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/White/Paddy/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/White/Paddy/3.png"],
			rating: 2,
			description: "fusce sit in quis definitionem sem noster sollicitudin",
			price: 47.02,
			authorID: usersIDs[7],
			id: nftsIDs[45]
		),
		.init(
			createdAt: "2023-10-20T10:23:01.305Z[GMT]".ISO8601Date,
			name: "eleifend mutat",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Kaydan/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Kaydan/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Kaydan/3.png"],
			rating: 2,
			description: "tacimates docendi efficitur tempus non quod cras pellentesque commune",
			price: 16.95,
			authorID: usersIDs[7],
			id: nftsIDs[46]
		),
		.init(
			createdAt: "2023-07-11T00:08:48.728Z[GMT]".ISO8601Date,
			name: "dolorum potenti",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Lilo/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Lilo/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Pink/Lilo/3.png"],
			rating: 2,
			description: "mediocritatem interdum eleifend penatibus adipiscing mattis",
			price: 40.59,
			authorID: usersIDs[7],
			id: nftsIDs[47]
		),
		.init(
			createdAt: "2023-06-22T07:37:31.777Z[GMT]".ISO8601Date,
			name: "fastidii cetero tamquam",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Bethany/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Bethany/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Bethany/3.png"],
			rating: 2,
			description: "scripserit auctor sale quis maiorum",
			price: 49.99,
			authorID: usersIDs[9],
			id: nftsIDs[48]
		),
		.init(
			createdAt: "2023-08-04T17:04:46.661Z[GMT]".ISO8601Date,
			name: "iaculis commune",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Mowgli/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Mowgli/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Mowgli/3.png"],
			rating: 2,
			description: "dolores doctus enim maximus doming",
			price: 47.39,
			authorID: usersIDs[9],
			id: nftsIDs[49]
		),
		.init(
			createdAt: "2023-06-10T11:42:16.363Z[GMT]".ISO8601Date,
			name: "minim class",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Lucky/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Lucky/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Lucky/3.png"],
			rating: 2,
			description: "definitionem interesset nostrum quod theophrastus",
			price: 27.32,
			authorID: usersIDs[9],
			id: nftsIDs[50]
		),
		.init(
			createdAt: "2023-08-19T16:58:19.859Z[GMT]".ISO8601Date,
			name: "nonumes quo",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Josie/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Josie/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Josie/3.png"],
			rating: 2,
			description: "turpis maximus vis senectus utinam persius equidem",
			price: 13.44,
			authorID: usersIDs[9],
			id: nftsIDs[51]
		),
		.init(
			createdAt: "2023-10-15T12:48:12.554Z[GMT]".ISO8601Date,
			name: "postea numquam dignissim",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Olaf/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Olaf/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Olaf/3.png"],
			rating: 2,
			description: "graecis his curabitur lacus meliore tamquam accusata nec aliquip",
			price: 33.23,
			authorID: usersIDs[9],
			id: nftsIDs[52]
		),
		.init(
			createdAt: "2023-10-08T07:43:22.944Z[GMT]".ISO8601Date,
			name: "taciti mediocritatem splendide",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Finn/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Finn/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Finn/3.png"],
			rating: 3,
			description: "explicari lobortis rutrum evertitur fugit convenire ligula",
			price: 28.27,
			authorID: usersIDs[9],
			id: nftsIDs[53]
		),
		.init(
			createdAt: "2023-07-01T23:14:47.494Z[GMT]".ISO8601Date,
			name: "voluptatum ius",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Lark/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Lark/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Beige/Lark/3.png"],
			rating: 3,
			description: "posse honestatis lobortis tritani scelerisque inimicus",
			price: 49.64,
			authorID: usersIDs[9],
			id: nftsIDs[54]
		),
		.init(
			createdAt: "2023-06-07T18:53:46.914Z[GMT]".ISO8601Date,
			name: "imperdiet eget",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Luna/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Luna/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Luna/3.png"],
			rating: 3,
			description: "voluptaria equidem oporteat volutpat nisi interdum quas",
			price: 31.64,
			authorID: usersIDs[9],
			id: nftsIDs[55]
		),
		.init(
			createdAt: "2023-09-18T00:04:07.524Z[GMT]".ISO8601Date,
			name: "quem non suavitate",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Dominique/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Dominique/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Dominique/3.png"],
			rating: 3,
			description: "leo liber nobis nisi animal posidonium facilisi mauris",
			price: 8.04,
			authorID: usersIDs[9],
			id: nftsIDs[56]
		),
		.init(
			createdAt: "2023-06-01T06:26:53.123Z[GMT]".ISO8601Date,
			name: "velit facilisi",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Piper/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Piper/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Piper/3.png"],
			rating: 3,
			description: "mus inceptos sociosqu te orci ut hendrerit vix",
			price: 32.89,
			authorID: usersIDs[10],
			id: nftsIDs[57]
		),
		.init(
			createdAt: "2023-07-11T10:18:42.7Z[GMT]".ISO8601Date,
			name: "dolorum mandamus assueverit",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Daisy/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Daisy/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Peach/Daisy/3.png"],
			rating: 3,
			description: "doctus libris no egestas adolescens massa vituperata fabellas pri",
			price: 19.99,
			authorID: usersIDs[10],
			id: nftsIDs[58]
		),
		.init(
			createdAt: "2023-07-07T05:50:45.848Z[GMT]".ISO8601Date,
			name: "rutrum movet tristique",
			imagesURLsStrings: ["https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Willow/1.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Willow/2.png", "https://code.s3.yandex.net/Mobile/iOS/NFT/Yellow/Willow/3.png"],
			rating: 3,
			description: "accumsan appareat dolor volutpat volutpat class maecenas in affert",
			price: 3.35,
			authorID: usersIDs[10],
			id: nftsIDs[59]
		)
	]
}

