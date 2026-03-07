//
//  CurrencyEntity.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 19.01.2026.
//

import SwiftData

@Model
final class CurrencyEntity {
	var fullName: String
	var shortName: String
	var imageURLString: String
	@Attribute(.unique) var id: String
	
	init(from dto: CurrencyResponse) {
		fullName = dto.fullName
		shortName = dto.shortName
		imageURLString = dto.imageURLString
		id = dto.id
	}
	
	var toDTO: CurrencyResponse {
		.init(
			fullName: fullName,
			shortName: shortName,
			imageURLString: imageURLString,
			id: id
		)
	}
	
	func update(with dto: CurrencyResponse) {
		fullName = dto.fullName
		shortName = dto.shortName
		imageURLString = dto.imageURLString
	}
}
