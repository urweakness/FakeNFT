//
//  CardVault.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

import Foundation

final class CardVault: @unchecked Sendable {
	static let shared = CardVault()
	private var tokens = [String: String]()
	private let lock = NSLock()
	
	func tokenize(card: CardDetails) -> String {
		lock.lock(); defer { lock.unlock() }
		let token = "pst_" + UUID().uuidString.prefix(8)
		tokens.updateValue(card.number, forKey: token)
		return token
	}
	
	func consume(token: String) -> String? {
		lock.lock(); defer { lock.unlock() }
		return tokens.removeValue(forKey: token)
	}
}
