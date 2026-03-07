//
//  SettingsProfileImageDetailBackgroundView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SettingsProfileImageDetailBackgroundView: View {
	let radius: CGFloat
	
	var body: some View {
		RadialGradient(
			colors: [.ypWhite, .ypGrayUniversal],
			center: .center,
			startRadius: 30,
			endRadius: radius
		)
	}
}
