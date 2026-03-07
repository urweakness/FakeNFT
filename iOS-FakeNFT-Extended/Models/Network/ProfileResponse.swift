//
//  ProfileResponse.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 05.12.2025.
//

struct ProfileResponse: Codable, Identifiable, Equatable {
	let name: String
	let avatarURLString: String
	let description: String
	let websiteURLString: String
	let id: String
	
	init(
		name: String = "",
		avatarURLString: String = "",
		description: String = "",
		websiteURLString: String = "",
		id: String = ""
	) {
		self.name = name
		self.avatarURLString = avatarURLString
		self.description = description
		self.websiteURLString = websiteURLString
		self.id = id
	}
}
