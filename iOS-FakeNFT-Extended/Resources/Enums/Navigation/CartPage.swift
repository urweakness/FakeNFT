//
//  CartPage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 06.01.2026.
//


enum CartPage {
	case paymentMethodChoose
	case successPayment
}

// --- conformances ---
extension CartPage: Identifiable {
	var id: String { "\(self)" }
}

extension CartPage: Hashable {
	static func == (lhs: Self, rhs: Self) -> Bool {
		lhs.hashValue == rhs.hashValue
	}
	
	func hash(into hasher: inout Hasher) {
		hasher.combine(id)
	}
}
