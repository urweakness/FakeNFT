//
//  OwnedItem.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 15.01.2026.
//

import SwiftData

@Model
final class OwnedItem: StringIDModel {
	@Attribute(.unique) var id: String
	init(id: String) { self.id = id }
}
