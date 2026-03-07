//
//  NFTButtonStyle.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.12.2025.
//

import SwiftUI

private struct NFTButtonStyle: ButtonStyle {
	let filled: Bool
	let clipped: Bool
	
	@Environment(\.isEnabled) private var isEnabled: Bool
	@Environment(\.colorScheme) private var theme
	
	func makeBody(configuration: Configuration) -> some View {
		configuration.label
			.padding(10)
			.font(.regular15)
			.foregroundStyle(filled ? .ypWhite : .cyan)
			.frame(maxWidth: clipped ? nil : .infinity)
			.background(
				Capsule()
					.fill(filled ? Color.cyan : Color.clear)
					.stroke(.cyan, lineWidth: 1)
			)
			.background(
				Capsule()
					.fill(.ypWhite)
			)
			.opacity(configuration.isPressed ? 0.5 : 1)
			.brightness(brightness)
			.padding(.top, 16)
	}
	
	private var brightness: CGFloat {
		switch theme {
		case .dark:
			isEnabled ? 0 : -0.5
		case .light:
			isEnabled ? 0 : 0.5
		@unknown default:
			0
		}
	}
}

// MARK: - View Helpers
extension View {
	func nftButtonStyle(filled: Bool = false, clipped: Bool = false) -> some View {
		self
			.buttonStyle(NFTButtonStyle(filled: filled, clipped: clipped))
	}
}


// MARK: - Preview
#if DEBUG
#Preview {
	
	@Previewable @State var isEnabled = true
	
	ZStack {
		Color.ypWhite.ignoresSafeArea()
		VStack {
			Button(action: {}) {
				Text("Hello World!")
			}
			.nftButtonStyle()
			.disabled(!isEnabled)
			
			Button(action: {}) {
				Text("Hello World!")
			}
			.nftButtonStyle(filled: true)
			.disabled(!isEnabled)
		}
		.padding(.horizontal)
	}
	.onAppear {
		withAnimation(.easeInOut(duration: 0.5).repeatForever().speed(0.5)) {
//			isEnabled.toggle()
		}
	}
}
#endif
