//
//  OTPVerificationResendButtonView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 31.01.2026.
//

import SwiftUI

struct OTPVerificationResendButtonView: View {
	let isLoading: Bool
	let performOTPSender: () -> Void
	let estimatedOTPResendTime: Int?
	
	var body: some View {
		if isLoading {
			ProgressView()
				.progressViewStyle(.circular)
				.transition(.scale)
		} else {
			Button(action: performOTPSender) {
				Group {
					if let estimatedOTPResendTime {
						let minutes = estimatedOTPResendTime / 60
						let seconds = estimatedOTPResendTime % 60
						
						if minutes > 0 {
							Text("Resend one-time code in \(minutes)m \(seconds)s")
						} else {
							Text("Resend one-time code in \(estimatedOTPResendTime)s")
						}
					} else {
						Text("Resend one-time code")
					}
				}
				.contentTransition(.numericText())
			}
			.disabled(estimatedOTPResendTime != nil)
			.transition(.scale)
		}
	}
}
