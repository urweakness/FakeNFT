//
//  AuthorizationTopToolbarView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 31.01.2026.
//

import SwiftUI

struct AuthorizationTopToolbarView: View {
	let backAction: () -> Void
	let proceedAction: () -> Void
	let isOTP: Bool
	let isLoading: Bool
	let phoneNumberCount: Int
	
	var body: some View {
		HStack {
			leftButton
			Spacer()
			rightButton
		}
		.padding([.horizontal, .top])
	}
	
	private var leftButton: some View {
		Button(action: backAction) {
			Circle()
				.fill(.regularMaterial)
				.stroke(.ultraThinMaterial, lineWidth: 1)
				.frame(width: 44)
				.overlay {
					Image.chevronLeft
						.font(.chevronLeftIcon)
						.scaleEffect(1.2)
				}
		}
	}
	
	private var rightButton: some View {
		Button(action: proceedAction) {
			Circle()
				.fill(.regularMaterial)
				.stroke(.ultraThinMaterial, lineWidth: 1)
				.frame(width: 44)
				.overlay {
					if isLoading {
						ProgressView()
							.progressViewStyle(.circular)
					} else {
						Image.chevronRight
							.font(.chevronLeftIcon)
							.scaleEffect(1.2)
					}
				}
				.animation(
					Constants.defaultAnimation,
					value: isLoading
				)
		}
		.scaleEffect(isOTP ? 0 : 1)
		.disabled(phoneNumberCount < 10)
		.animation(Constants.defaultAnimation, value: phoneNumberCount)
	}
}
