//
//  CatalogPage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 07.01.2026.
//


enum CatalogPage {
    case catalogDetails(catalog: CatalogCollectionItemResponse)
}

// --- conformances ---
extension CatalogPage: CustomDebugStringConvertible {
	var debugDescription: String {
		switch self {
		case .catalogDetails:
			"catalogDetails"
		}
	}
}

extension CatalogPage: Identifiable {
	var id: String { "\(self)" }
}

extension CatalogPage: Hashable {
	static func == (lhs: Self, rhs: Self) -> Bool {
		lhs.hashValue == rhs.hashValue
	}
	
	func hash(into hasher: inout Hasher) {
		hasher.combine(id)
	}
}
