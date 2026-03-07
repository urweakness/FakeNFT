//
//  MorphingSymbolViewCanvas.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 30.01.2026.
//

import SwiftUI

struct MorphingSymbolViewCanvas<Symbols: View>: View {
	let isSymbol: Bool
	let foregroundColor: Color
	let opaque: Bool
	let colorMode: ColorRenderingMode
	let rendersAsynchronously: Bool
	let symbols: () -> Symbols
	
	init(
		isSymbol: Bool,
		foregroundColor: Color,
		opaque: Bool = false,
		colorMode: ColorRenderingMode = .nonLinear,
		rendersAsynchronously: Bool = true,
		@ViewBuilder symbols: @escaping () -> Symbols
	) {
		self.isSymbol = isSymbol
		self.foregroundColor = foregroundColor
		self.opaque = opaque
		self.colorMode = colorMode
		self.rendersAsynchronously = rendersAsynchronously
		self.symbols = symbols
	}
	
	var body: some View {
		Canvas(
			opaque: opaque,
			colorMode: colorMode,
			rendersAsynchronously: rendersAsynchronously
		) { ctx, size in
			guard let renderedImage = ctx.resolveSymbol(id: 0) else { return }
			
			if isSymbol {
				ctx
					.addFilter(
						.alphaThreshold(
							min: 0.4,
							color: foregroundColor
						)
					)
			}
			ctx
				.draw(
					renderedImage,
					at: .init(
						x: size.width / 2,
						y: size.height / 2
					)
				)
			
		} symbols: {
			symbols()
				.tag(0)
		}
	}
}
