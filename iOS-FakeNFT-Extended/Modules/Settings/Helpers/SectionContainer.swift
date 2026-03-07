//
//  SectionContainer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import Foundation

struct SectionContainer: Identifiable {
	let contents: [SectionContent]
	let id = UUID().uuidString
}
