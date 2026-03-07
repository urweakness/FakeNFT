//
//  NFTEntity.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 13.01.2026.
//

import Foundation
import SwiftData

@Model
final class NFTEntity {
	@Attribute(.unique) var id: String
	var createdAt: Date
	var name: String
	var imagesURLsStrings: [String]
	var rating: Decimal
	var dscr: String
	var price: Decimal
	var authorID: String
	
	init(from dto: NFTResponse) {
		self.id = dto.id
		self.createdAt = dto.createdAt
		self.name = dto.name
		self.imagesURLsStrings = dto.imagesURLsStrings
		self.rating = dto.rating
		self.dscr = dto.description
		self.price = dto.price
		self.authorID = dto.authorID
	}
	
	init(from dto: NFTModelContainer) {
		self.id = dto.nft.id
		self.createdAt = dto.nft.createdAt
		self.name = dto.nft.name
		self.imagesURLsStrings = dto.nft.imagesURLsStrings
		self.rating = dto.nft.rating
		self.dscr = dto.nft.description
		self.price = dto.nft.price
		self.authorID = dto.nft.authorID
	}
	
	func update(from dto: NFTResponse) {
		self.name = dto.name
		self.price = dto.price
		self.rating = dto.rating
		self.imagesURLsStrings = dto.imagesURLsStrings
		self.dscr = dto.description
		self.authorID = dto.authorID
		self.createdAt = dto.createdAt
	}
	
	var toDTO: NFTResponse {
		.init(
			createdAt: createdAt,
			name: name,
			imagesURLsStrings: imagesURLsStrings,
			rating: rating,
			description: dscr,
			price: price,
			authorID: authorID,
			id: id
		)
	}
}
