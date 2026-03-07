//
//  SettingsProfileImageDetailTextContent.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SettingsProfileImageDetailTextContent: View {
	let username: String
	let phoneNumber: String
	let tag: String
	let state: ImageDetailState
	let headerOffset: CGFloat
	let progress: CGFloat
	
	var body: some View {
		VStack(alignment: state.textAlignment) {
			Text(username)
				.font(.title)
				.foregroundStyle(.ypBlack)
				.fontWeight(.bold)
				.offset(y: headerOffset)
				.opacity(headerOffset == 0 ? 1 : 0)
			
			Text("\(phoneNumber) • \(tag)")
				.font(.subheadline)
				.foregroundStyle(.gray)
				.fontWeight(.regular)
				.opacity(1 - progress)
		}
		.scaleEffect(1 - abs(progress) * 0.17)
		.fontDesign(.rounded)
		.padding(.bottom)
		.padding(.horizontal)
	}
}
