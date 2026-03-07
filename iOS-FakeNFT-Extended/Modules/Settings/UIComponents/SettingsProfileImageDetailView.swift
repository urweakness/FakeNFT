//
//  SettingsProfileImageDetailView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SettingsProfileImageDetailView: View {
	typealias ImageView = SettingsProfileImageDetailImageView
	typealias BackgroundView = SettingsProfileImageDetailBackgroundView
	typealias TextContent = SettingsProfileImageDetailTextContent
	
	let state: ImageDetailState
	let geo: GeometryProxy
	let headerOffset: CGFloat
	let dissapearProgress: CGFloat
	
	let namespace: Namespace.ID
	@Binding var currentImageURLString: String?
	let imagesURLsStrings: [String]
	let username: String
	let phoneNumber: String
	let tag: String
	
	var body: some View {
		VStack(spacing: 16) {
			Spacer()
			
			ImageView(
				state: state,
				dissapearProgress: max(0, dissapearProgress),
				size: geo.size,
				imagesURLsStrings: imagesURLsStrings,
				imageURLString: $currentImageURLString,
				namespace: namespace
			)
			
			Spacer()
		}
		.frame(
			width: geo.size.width,
			height: geo.size.height * state.heightRatio
		)
		.overlay(alignment: .bottom, content: textBackground)
		.overlay(alignment: .top, content: imagesIndicators)
		.overlay(alignment: state.alignment) {
			TextContent(
				username: username,
				phoneNumber: phoneNumber,
				tag: tag,
				state: state,
				headerOffset: headerOffset,
				progress: dissapearProgress
			)
		}
//		.background(
//			BackgroundView(radius: geo.size.width)
//				.opacity(headerOffset == 0 ? 1 : 0)
//		)
		.stretchyOffset(
			config: .init(
				size: geo.size,
				scrollAxis: .vertical,
				edges: .top
			)
		)
//		.clipShape(.rect)
//		.clipShape(
//			UnevenRoundedRectangle(
//				bottomLeadingRadius: 32,
//				bottomTrailingRadius: 32
//			)
//		)
	}
	
	private func textBackground() -> some View {
		Rectangle()
			.fill(
				LinearGradient(
					colors: [.ypWhite, .clear],
					startPoint: .bottom,
					endPoint: .top
				)
			)
			.frame(height: geo.size.height * 0.2)
	}
	
	@ViewBuilder
	private func imagesIndicators() -> some View {
		if case .big = state {
			HStack {
				ForEach(imagesURLsStrings, id: \.self) { string in
					RoundedRectangle(cornerRadius: 8)
						.fill(
							.ypBlack.opacity(string == currentImageURLString ? 1 : 0.4)
						)
						.frame(height: 2)
				}
			}
			.padding(.horizontal)
			.padding(.top, geo.safeAreaInsets.top / 2 - 4)
			.background(
				Rectangle()
					.fill(
						LinearGradient(
							colors: [.black.opacity(0.8), .black.opacity(0.6), .clear],
							startPoint: .top,
							endPoint: .bottom
						)
					)
					.scaleEffect(3, anchor: .top)
			)
			.transition(.opacity)
		}
	}
}
