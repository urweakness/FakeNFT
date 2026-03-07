//
//  SettingsNavigationToolbarView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SettingsNavigationToolbarView: View {
	let headerPinned: Bool
	let username: String
	let leadingAction: () -> Void
	let trailingAction: () -> Void
	
	private let buttonSize: CGFloat = 38
	
	var body: some View {
		HStack {
			leadingButton
			Spacer()
			trailingButton
		}
		.frame(height: buttonSize)
		.padding(8)
		.overlay(alignment: .center, content: headerTitle)
		.background(background)
	}
}

// MARK: - SettingsNavigationToolbarView Extensions
// --- subviews ---
private extension SettingsNavigationToolbarView {
	var leadingButton: some View {
		Button(action: leadingAction) {
			Image(systemName: "qrcode")
				.resizable()
				.fontWeight(.light)
				.foregroundStyle(.ypBlack)
				.padding(buttonSize * 0.3)
				.background(
					Circle()
						.fill(.regularMaterial)
						.stroke(.ultraThickMaterial, lineWidth: 1)
				)
				.aspectRatio(1, contentMode: .fill)
				.frame(width: buttonSize)
		}
		.buttonStyle(.plain)
	}
	
	var trailingButton: some View {
		Button(action: trailingAction) {
			Text("Изм.")
				.font(.system(.body, design: .rounded, weight: .regular))
				.foregroundStyle(.ypBlack)
				.padding(.horizontal, buttonSize * 0.25)
				.padding(.vertical, 6)
				.background(
					Capsule()
						.fill(.regularMaterial)
						.stroke(.ultraThickMaterial, lineWidth: 1)
				)
		}
		.buttonStyle(.plain)
	}
	
	@ViewBuilder
	func headerTitle() -> some View {
		if headerPinned {
			Text(username)
				.font(.headline)
				.foregroundStyle(.ypBlack)
				.fontWeight(.bold)
		}
	}
	
	@ViewBuilder
	var background: some View {
		if headerPinned {
			RoundedRectangle(cornerRadius: 24)
				.fill(.bar)
				.frame(maxWidth: .infinity, maxHeight: .infinity)
				.ignoresSafeArea(.container, edges: .top)
		}
	}
}
