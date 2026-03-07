//
//  Tab.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 03.12.2025.
//

import SwiftUI

enum Tab: String, CaseIterable, Identifiable {
	case catalog
	case cart
	case statistics
	case settings
	
	var title: LocalizedStringResource {
		switch self {
		case .catalog:
			.catalog
		case .cart:
			.cart
		case .statistics:
			.statistics
		case .settings:
			.settings
		}
	}
	
	var imageView: Image {
		switch self {
		case .catalog:
			Image.catalog
		case .cart:
			Image.shoppingBag
		case .statistics:
			Image.statistics
		case .settings:
			Image.settings
		}
	}
	
	@ViewBuilder
	func label() -> some View {
		Text(title)
		imageView
	}
	
	var id: Self { self }
}
