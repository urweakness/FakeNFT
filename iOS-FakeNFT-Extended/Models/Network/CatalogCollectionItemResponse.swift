//
//  NFTCollectionItemResponse.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 05.12.2025.
//

import Foundation

struct CatalogCollectionResponse: RequestParsable {
	let itemsIDs: [String]
	let id: String
	let page: Int
}

struct CatalogCollectionItemResponse: Equatable, RequestParsable {
    let createdAt: Date
    let name: String
    let coverImageURLString: String
    let nftsIDs: [String]
    let description: String
    let authorName: String
	let websiteURLString: String
    let id: String
    
    enum CodingKeys: String, CodingKey {
        case createdAt, name, description, id
		case authorName = "author"
		case websiteURLString = "website"
        case coverImageURLString = "cover"
        case nftsIDs = "nfts"
    }
    
    static var mock1: Self {
        .init(
			createdAt: .now,
            name: "Apple",
            coverImageURLString: "https://media.licdn.com/dms/image/v2/C4D1BAQGJgXId5M1-Tg/company-background_10000/company-background_10000/0/1583287086849?e=2147483647&v=beta&t=oy6T4gqeNadNUqI0VnYvk-e7gErtEDEgnb2Nvk6xMWg",
            nftsIDs: [
                "d6a02bd1-1255-46cd-815b-656174c1d9c0"
            ],
            description: "description",
			authorName: "author",
			websiteURLString: "http://google.com",
            id: UUID().uuidString
        )
    }
    
    static var mock2: Self {
        .init(
			createdAt: .now,
            name: "Banana",
            coverImageURLString: "https://media.licdn.com/dms/image/v2/C4D1BAQGJgXId5M1-Tg/company-background_10000/company-background_10000/0/1583287086849?e=2147483647&v=beta&t=oy6T4gqeNadNUqI0VnYvk-e7gErtEDEgnb2Nvk6xMWg",
            nftsIDs: [
                "d6a02bd1-1255-46cd-815b-656174c1d9c0",
                "f380f245-0264-4b42-8e7e-c4486e237504"
            ],
            description: "description",
			authorName: "author",
			websiteURLString: "https://google.com",
            id: UUID().uuidString
        )
    }
    
    static var mock3: Self {
        .init(
			createdAt: .now,
            name: "Cherry",
            coverImageURLString: "https://media.licdn.com/dms/image/v2/C4D1BAQGJgXId5M1-Tg/company-background_10000/company-background_10000/0/1583287086849?e=2147483647&v=beta&t=oy6T4gqeNadNUqI0VnYvk-e7gErtEDEgnb2Nvk6xMWg",
            nftsIDs: [
                "d6a02bd1-1255-46cd-815b-656174c1d9c0",
                "f380f245-0264-4b42-8e7e-c4486e237504",
                "c14cf3bc-7470-4eec-8a42-5eaa65f4053c"
            ],
            description: "description",
			authorName: "author",
			websiteURLString: "htpps://google.com",
            id: UUID().uuidString
        )
    }
}

extension CatalogCollectionItemResponse {
	enum SortingKeys: String {
		case createdAtAsc, createdAtDesc
		case nameAsc, nameDesc
		case nftsIDsCountAsc, nftsIDsCountDesc
		case authorNameAsc, authorNameDesc
		case id
	}
	
	static func sort(items: [CatalogCollectionItemResponse], by query: String) -> [CatalogCollectionItemResponse] {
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
				
			case .nftsIDsCountAsc:
				lhs.nftsIDs.count < rhs.nftsIDs.count
			case .nftsIDsCountDesc:
				lhs.nftsIDs.count > rhs.nftsIDs.count
				
			case .authorNameAsc:
				lhs.authorName.localizedCaseInsensitiveCompare(rhs.authorName) == .orderedAscending
			case .authorNameDesc:
				lhs.authorName.localizedCaseInsensitiveCompare(rhs.authorName) == .orderedDescending
				
			case .id:
				lhs.id < rhs.id
			}
		}
	}
}
