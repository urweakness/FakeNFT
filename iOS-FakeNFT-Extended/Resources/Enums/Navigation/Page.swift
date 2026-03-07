//
//  Page.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 03.12.2025.
//

import Foundation

enum Page {
	case main
	
	case nftDetail(
		model: NFTModelContainer,
		authorID: String,
		authorCollection: [Dictionary<String, NFTModelContainer?>.Element],
		authorWebsiteURLString: String
	)
	
	case aboutAuthor(urlString: String)
	
	case profile(ProfilePage)
	case catalog(CatalogPage)
	case cart(CartPage)
	case statistics(StatisticsPage)
}

// MARK: - Page extensions
// --- properties ---
extension Page: CustomDebugStringConvertible {
	var hasNotBackButton: Bool {
		switch self {
		case .cart(.successPayment):
			true
		default:
			false
		}
	}
	
	var debugDescription: String {
		switch self {
		case .main:
			"main"
		case .nftDetail:
			"nftDetail"
		case .aboutAuthor:
			"aboutAuthor"
		
		case .profile(let profilePage):
			"profile(\(profilePage.debugDescription))"
			
		case .catalog(let catalogPage):
			"catalog(\(catalogPage.debugDescription))"
			
		case .cart(let cartPage):
			"cart(\(cartPage))"
			
		case .statistics(let statisticsPage):
			"statistics(\(statisticsPage.debugDescription))"
		}
	}
}

// --- conformances
extension Page: Identifiable {
	var id: String { "\(self)" }
}

extension Page: Hashable {
	static func == (lhs: Page, rhs: Page) -> Bool {
		lhs.hashValue == rhs.hashValue
	}
	
	func hash(into hasher: inout Hasher) {
		hasher.combine(id)
	}
}
