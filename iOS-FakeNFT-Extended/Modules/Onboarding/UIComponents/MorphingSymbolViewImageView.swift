//
//  MorphingSymbolViewImageView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 30.01.2026.
//

import SwiftUI

struct MorphingSymbolViewImageView: View {
	@Binding var radius: CGFloat
	let isSymbol: Bool
	@Binding var displayingSymbol: String
	let initialRadius: CGFloat
	let trigger: Bool
	let nextSymbol: String
	let value: CGFloat
	let progress: CGFloat
	let config: MorphingSymbolView.Config
	
	var body: some View {
		KeyframeAnimator(
			initialValue: CGFloat.zero,
			trigger: trigger
		) { radius in
			Group {
				if isSymbol {
					symbolImage(radius)
				} else {
					customImage(radius)
				}
			}
			.rotation3DEffect(
				.degrees(radius * initialRadius),
				axis: (x: 0, y: 0, z: 1)
			)
			.frame(width: config.size.width, height: config.size.height)
			.onChange(of: radius) { _, value in
				self.radius = value
				if displayingSymbol != nextSymbol {
					withAnimation(config.symbolAnimation) {
						displayingSymbol = nextSymbol
					}
				}
			}
		} keyframes: { _ in
			CubicKeyframe(initialRadius, duration: 0)
			CubicKeyframe(0, duration: config.keyframeDuration)
		}
		.rotation3DEffect(.degrees(progress * 45), axis: (x: 0, y: 0, z: 1))
		.blur(radius: isSymbol ? abs(value) : 0)
		.animation(Constants.defaultAnimation, value: isSymbol)
	}
}

// MARK: - MorphingSymbolViewImageView Extensions
// --- subviews ---
private extension MorphingSymbolViewImageView {
	func customImage(_ radius: CGFloat) -> some View {
		Image(displayingSymbol)
			.resizable()
			.aspectRatio(1, contentMode: .fit)
			.symbolEffect(.wiggle, value: trigger)
			.frame(width: config.size.width * 0.4)
			.overlay {
				Circle()
					.fill(.ypBlack)
					.opacity(progress)
			}
			.clipShape(
				RoundedRectangle(
					cornerRadius: value * 7 * (1 - radius)
				)
			)
	}
	
	func symbolImage(_ radius: CGFloat) -> some View {
		Image(systemName: displayingSymbol)
			.font(config.font)
			.blur(radius: radius)
			.transition(
				.opacity.combined(with: .scale(scale: 0, anchor: .center))
			)
	}
}
