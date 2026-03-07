//
//  ProfileEntity.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 19.01.2026.
//

import SwiftData

@Model
final class ProfileEntity {
	var name: String
	var avatarURLString: String
	var dscr: String
	var websiteURLString: String
	@Attribute(.unique) var id: String
	
	init(from payload: ProfileResponse) {
		self.name = payload.name
		self.avatarURLString = payload.avatarURLString
		self.dscr = payload.description
		self.websiteURLString = payload.websiteURLString
		self.id = payload.id
	}
	
	var toDTO: ProfileResponse {
		ProfileResponse(
			name: name,
			avatarURLString: avatarURLString,
			description: dscr,
			websiteURLString: websiteURLString,
			id: id
		)
	}
}
