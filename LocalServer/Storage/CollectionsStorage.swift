//
//  CollectionsStorage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

import Foundation

struct CollectionsStorage: @unchecked Sendable {
	private(set) var collectionsResponse = _collectionsResponseMock
	private(set) var collections = _collectionsMock
}

fileprivate var _collectionsResponseMock: CatalogCollectionResponse {
	.init(
		itemsIDs: collectionsIDs,
		id: UUID().uuidString,
		page: -1
	)
}

fileprivate var _collectionsMock: [CatalogCollectionItemResponse] {
	[
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[0]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "afksdjnf annsnjs",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[1]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[2]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[3]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[4]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[5]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[6]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[7]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[8]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[9]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[10]
		),
		.init(
			createdAt: "2023-11-21T15:21:36.683Z[GMT]".ISO8601Date,
			name: "singulis epicuri",
			coverImageURLString: "https://code.s3.yandex.net/Mobile/iOS/NFT/Обложки_коллекций/Brown.png",
			nftsIDs: [
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
				nftsIDs.randomElement()!,
			],
			description: "curabitur feugait a definitiones singulis movet eros aeque mucius evertitur assueverit et eam",
			authorName: "Lourdes Harper",
			websiteURLString: "https://lourdes_harper.fakenfts.org/",
			id: collectionsIDs[11]
		)
	]
}
