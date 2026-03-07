//
//  MorphingSymbolView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 30.01.2026.
//

import SwiftUI

struct MorphingSymbolView: View {
	@Binding var radius: CGFloat
	let symbol: String
	let isSymbol: Bool
	let progress: CGFloat
	let config: Config

	@State private var trigger = false
	@State private var displayingSymbol = ""
	@State private var nextSymbol = ""
	@State private var initialRadius = CGFloat.zero
	
	var body: some View {
		MorphingSymbolViewCanvas(isSymbol: isSymbol, foregroundColor: config.foregroundColor) {
			MorphingSymbolViewImageView(
				radius: $radius,
				isSymbol: isSymbol,
				displayingSymbol: $displayingSymbol,
				initialRadius: initialRadius,
				trigger: trigger,
				nextSymbol: nextSymbol,
				value: progress * config.radius,
				progress: progress,
				config: config
			)
		}
		.frame(width: config.size.width, height: config.size.height)
		.onChange(of: symbol) { _, value in
			trigger.toggle()
			nextSymbol = value
		}
		.task {
			guard displayingSymbol == "" else { return }
			displayingSymbol = symbol
		}
		.onChange(of: progress) { oldValue, newValue in
			guard abs(oldValue - newValue) < 0.1 else { return }
			initialRadius = abs(newValue * config.radius)
		}
		.allowsHitTesting(false)
	}
	
	struct Config {
		let font: Font
		let size: CGSize
		let radius: CGFloat
		let foregroundColor: Color
		let keyframeDuration: CGFloat = 0.5
		let symbolAnimation: Animation = .smooth(duration: 0.5, extraBounce: 0)
	}
}

#if DEBUG
#Preview {
	MorphingSymbolView(
		radius: .constant(0),
		symbol: "gearshape.fill",
		isSymbol: true,
		progress: 0,
		config: .init(
			font: .system(size: 100, weight: .bold, design: .rounded),
			size: .init(width: 250, height: 200),
			radius: 15,
			foregroundColor: .ypBlack
		)
	)
}
#endif
