//
//  SplashView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 04.12.2025.
//

import SwiftUI

struct SplashView: View {
	let onComplete: () -> Void

	var body: some View {
		ZStack {
			Color.ypWhite.ignoresSafeArea()
			
			Image(.vector)
		}
		.task {
			HapticPerfromer.shared.play(.splashWave)
			try? await Task.sleep(for: Constants.splashPresentationDuration)
			onComplete()
		}
		.ignoresSafeArea()
	}
}

#if DEBUG
#Preview("Splash") {
	SplashView(onComplete: {})
}
#endif
