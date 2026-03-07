//
//  OnboardingIndicatorsView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 30.01.2026.
//

import SwiftUI

struct OnboardingIndicatorsView: View {
	private let indicatorWidth: CGFloat
	private let selectorWidth: CGFloat
	private let viewWidth: CGFloat
	private let offset: CGFloat
	
	private let indicatorHeight: CGFloat
	
	init(
		indicatorWidth: CGFloat = 15,
		indicatorHeight: CGFloat = 8,
		offset: CGFloat,
		screenWidth: CGFloat
	) {
		self.indicatorWidth = indicatorWidth
		self.indicatorHeight = indicatorHeight
		self.selectorWidth = indicatorWidth * 3
		self.viewWidth = (indicatorWidth + indicatorWidth / 4) * CGFloat(OnboardingSelection.allCases.count)
		self.offset = offset / screenWidth * indicatorWidth * 1.25
	}
	
	var body: some View {
		ZStack {
			background
			selector
		}
		.frame(
			width: viewWidth,
			alignment: .leading
		)
		.mask(indicators)
		.allowsHitTesting(false)
	}
}

// MARK: - OnboardingIndicatorsView Extensions
// --- subviews ---
private extension OnboardingIndicatorsView {
	var background: some View {
		Color.ypBlack.opacity(0.3)
			.frame(
				width: viewWidth,
				height: indicatorWidth
			)
	}
	
	var selector: some View {
		let selectorOffset = -selectorWidth + indicatorWidth / 2 + offset
		return Capsule()
			.fill(
				LinearGradient(
					colors: [.clear, .ypBlack, .clear],
					startPoint: .leading,
					endPoint: .trailing
				)
			)
			.frame(width: selectorWidth, height: indicatorWidth)
			.offset(x: selectorOffset)
	}
	
	var indicators: some View {
		HStack(spacing: indicatorWidth / 4) {
			ForEach(OnboardingSelection.allCases) { selection in
				Capsule()
					.frame(width: indicatorWidth, height: indicatorHeight)
			}
		}
	}
}
