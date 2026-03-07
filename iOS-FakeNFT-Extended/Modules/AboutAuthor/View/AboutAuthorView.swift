//
//  AboutAuthorView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.12.2025.
//

import SwiftUI

enum LoadingState {
	case idle, loading, error
}

struct AboutAuthorView: View {
	let websiteURLString: String
	
	@State private var loadingState: LoadingState = .idle
	@Environment(\.colorScheme) private var theme
	
	var body: some View {
		ZStack {
			Color.ypWhite.ignoresSafeArea()

			if let url = URL(string: websiteURLString) {
				WebViewRepresentable(
					url: url,
					loadingState: $loadingState,
					colorScheme: theme
				)
				.ignoresSafeArea(edges: .bottom)
			}
		}
	}
}

#Preview {
	NavigationStack {
		AboutAuthorView(websiteURLString: "https://www.google.com")
		.customNavigationBackButton(hasNotBackButton: true, backAction: {})
	}
}
