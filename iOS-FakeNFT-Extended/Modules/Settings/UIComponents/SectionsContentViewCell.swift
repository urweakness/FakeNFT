//
//  SectionsContentViewCell.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SectionsContentViewCell: View {
	let handler: @MainActor @Sendable (DeepLink) -> Void
	let content: SectionContent
	let isLast: Bool
	
	var body: some View {
		Button {
			handler(content.deepLink)
		} label: {
			HStack(spacing: 12) {
				Image(systemName: content.imageName)
					.resizable()
					.scaledToFit()
					.fontDesign(.rounded)
					.fontWeight(.bold)
					.foregroundStyle(content.color.gradient)
					.frame(width: 22, height: 22)
					
				Text(content.title)
					.font(.body)
					.fontWeight(.regular)
					.foregroundStyle(.ypBlack)
				Spacer()
				Text(content.detail ?? "")
					.font(.body)
					.fontWeight(.light)
					.foregroundStyle(.gray)
				Image.chevronRight
					.font(.chevronRightIcon)
					.foregroundStyle(.gray)
			}
		}
		
		if !isLast {
			Divider()
				.padding(.vertical, 12)
				.padding(.leading, 36)
				.padding(.trailing, 4)
		}
	}
}
