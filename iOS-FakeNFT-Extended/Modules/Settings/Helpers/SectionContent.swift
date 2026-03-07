//
//  SectionContent.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SectionContent: Identifiable, Equatable {
	let title: String
	let imageName: String
	let color: Color
	let deepLink: DeepLink
	let detail: String?
	let id = UUID().uuidString
	
	init(
		title: String,
		imageName: String,
		color: Color,
		deepLink: DeepLink,
		detail: String? = nil
	) {
		self.title = title
		self.imageName = imageName
		self.color = color
		self.deepLink = deepLink
		self.detail = detail
	}
}
