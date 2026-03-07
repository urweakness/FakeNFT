//
//  AuthorizationTextContentView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 31.01.2026.
//

import SwiftUI

struct AuthorizationTextContentView: View {
	let title: String
	let description: String
	
	var body: some View {
		VStack(spacing: 16) {
			Text(title)
				.font(.system(.largeTitle))
				.fontWeight(.thin)
			Text(description)
				.font(.system(.body))
				.fontWeight(.light)
		}
		.fontDesign(.rounded)
		.contentTransition(.numericText())
		.padding(.horizontal, 44)
		.multilineTextAlignment(.center)
		.animation(Constants.defaultAnimation, value: title)
		.animation(Constants.defaultAnimation, value: description)
	}
}
