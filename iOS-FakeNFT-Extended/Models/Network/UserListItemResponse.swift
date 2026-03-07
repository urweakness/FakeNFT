//
//  UserListItemResponse.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 05.12.2025.
//

import Foundation

struct UserListResponse: Codable, Identifiable {
	let itemsIDs: [String]
	let page: Int
	let id: String
}

struct UserListItemResponse: RequestParsable {
	let name: String
	let avatarURLString: String
	let description: String?
	let websiteURLString: String
	let nftsIDs: [String]
	let rating: Decimal
	let id: String
	
	init(
		name: String = "",
		avatarURLString: String = "",
		description: String? = nil,
		websiteURLString: String = "",
		nftsIDs: [String] = [],
		rating: Decimal = 5,
		id: String = ""
	) {
		self.name = name
		self.avatarURLString = avatarURLString
		self.description = description
		self.websiteURLString = websiteURLString
		self.nftsIDs = nftsIDs
		self.rating = rating
		self.id = id
	}
}

extension UserListItemResponse: Hashable {
	
	static var mock: Self {
		.init(
			name: "Jacob Rodriquez",
			avatarURLString: "https://avatars.mds.yandex.net/get-shedevrum/14810012/img_dc6143fba35211efbf2f463786c64669/orig",
			description: "Дизайнер из Казани, люблю цифровое искусство и бейглы. В моей коллекции уже 100+ NFT, и еще больше — на моём сайте. Открыт к коллаборациям.",
			websiteURLString: "https://practicum.yandex.ru/algorithms/",
			nftsIDs: [
				"1fda6f0c-a615-4a1a-aa9c-a1cbd7cc76ae",
				"77c9aa30-f07a-4bed-886b-dd41051fade2",
				"b3907b86-37c4-4e15-95bc-7f8147a9a660",
				"f380f245-0264-4b42-8e7e-c4486e237504",
				"9810d484-c3fc-49e8-bc73-f5e602c36b40",
				"c14cf3bc-7470-4eec-8a42-5eaa65f4053c",
				"b2f44171-7dcd-46d7-a6d3-e2109aacf520",
				"e33e18d5-4fc2-466d-b651-028f78d771b8",
				"db196ee3-07ef-44e7-8ff5-16548fc6f434",
				"e8c1f0b6-5caf-4f65-8e5b-12f4bcb29efb",
				"739e293c-1067-43e5-8f1d-4377e744ddde",
				"d6a02bd1-1255-46cd-815b-656174c1d9c0",
				"de7c0518-6379-443b-a4be-81f5a7655f48",
				"82570704-14ac-4679-9436-050f4a32a8a0"
			],
			rating: Decimal((1...5).randomElement() ?? 1),
			id: UUID().uuidString
		)
	}
}

extension UserListItemResponse {
	enum SortingKeys: String {
		case nameAsc, nameDesc
		case nftsIDsCountAsc, nftsIDsCountDesc
		case ratingAsc, ratingDesc
		case id
	}
	
	static func sort(items: [UserListItemResponse], by query: String) -> [UserListItemResponse] {
		guard let key = SortingKeys(rawValue: query) else { return items }
		
		return items.sorted { lhs, rhs in
			switch key {
			case .nameAsc:
				lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
			case .nameDesc:
				lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedDescending
				
			case .nftsIDsCountAsc:
				lhs.nftsIDs.count < rhs.nftsIDs.count
			case .nftsIDsCountDesc:
				lhs.nftsIDs.count > rhs.nftsIDs.count
				
			case .ratingAsc:
				lhs.rating < rhs.rating
			case .ratingDesc:
				lhs.rating > rhs.rating
				
			case .id:
				lhs.id < rhs.id
			}
		}
	}
}
