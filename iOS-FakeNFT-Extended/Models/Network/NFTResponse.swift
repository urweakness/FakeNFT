import Foundation

struct NFTResponse: RequestParsable {
	let createdAt: Date
	let name: String
	let imagesURLsStrings: [String]
	let rating: Decimal
	let description: String
	let price: Decimal
	let authorID: String
	let id: String
	
	static var mock: Self {
		.init(
			createdAt: Date.now,
			name: "Treasures of Westeros",
			imagesURLsStrings: [
				"https://public.bnbstatic.com/static/content/square/images/21ba7a4483794ab5a1bfb2cf9a3338ab.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Butter/1.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Butter/2.png",
				"https://code.s3.yandex.net/Mobile/iOS/NFT/Gray/Butter/3.png"
			],
			rating: Decimal(Int.random(in: 1...5)),
			description: "Bla Bla Bla",
			price: Decimal(Double.random(in: 1.11...15.99)),
			authorID: UserListItemResponse.mock.id,
			id: UUID().uuidString
		)
	}
	
	static var badImageURLMock: Self {
		.init(
			createdAt: Date.now,
			name: "Name",
			imagesURLsStrings: [],
			rating: Decimal(Int.random(in: 1...5)),
			description: "Bla Bla Bla",
			price: Decimal(Double.random(in: 1.11...15.99)),
			authorID: UserListItemResponse.mock.id,
			id: UUID().uuidString
		)
	}
}

extension NFTResponse {
	enum SortingKeys: String {
		case createdAtAsc, createdAtDesc
		case nameAsc, nameDesc
		case ratingAsc, ratingDesc
		case priceAsc, priceDesc
		case id
	}
	
	static func sort(items: [NFTResponse], by query: String) -> [NFTResponse] {
		guard let key = SortingKeys(rawValue: query) else { return items }
		
		return items.sorted { lhs, rhs in
			switch key {
			case .createdAtAsc:
				lhs.createdAt < rhs.createdAt
			case .createdAtDesc:
				lhs.createdAt > rhs.createdAt
				
			case .nameAsc:
				lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
			case .nameDesc:
				lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedDescending
				
			case .ratingAsc:
				lhs.rating < rhs.rating
			case .ratingDesc:
				lhs.rating > rhs.rating
				
			case .priceAsc:
				lhs.price < rhs.price
			case .priceDesc:
				lhs.price > rhs.price
				
			case .id:
				lhs.id < rhs.id
			}
		}
	}
}
