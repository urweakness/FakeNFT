//
//  SettingsSectionsContentView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SettingsSectionsContentView: View {
	let data: [SectionContainer]
	let handler: @MainActor @Sendable (DeepLink) -> Void
	
	var body: some View {
		VStack(spacing: 20) {
			ForEach(data) { section in
				VStack(spacing: 0) {
					ForEach(section.contents) { content in
						SectionsContentViewCell(
							handler: handler,
							content: content,
							isLast: content == section.contents.last
						)
					}
					.fontDesign(.rounded)
				}
				.padding(.horizontal)
				.padding(.vertical, 16)
				.background(
					RoundedRectangle(cornerRadius: 32)
						.fill(.bar)
				)
			}
		}
		.padding(.horizontal)
		.safeAreaPadding(.top)
	}
}
