//
//  L1Storage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 05.01.2026.
//

import Foundation

protocol PrimitiveType: Storable {}
extension Bool: PrimitiveType {}
extension String: PrimitiveType {}
extension Array: PrimitiveType where Element == String {}
extension Data: PrimitiveType {}

final class L1Storage: @unchecked Sendable {
	static let shared = L1Storage()
	private let storage = UserDefaults.standard
	private init() {}
	
	func set<T: PrimitiveType>(_ value: T, forKey key: String) {
		storage.set(value, forKey: key)
		proceedAuthIfNeeded(forKey: key)
	}
	
	func value<T: PrimitiveType>(forKey key: String) -> T? {
		storage.value(forKey: key) as? T
	}
}

// MARK: - L1Storage Extensions
// --- auth ---
private extension L1Storage {
	func proceedAuthIfNeeded(forKey key: String) {
		guard key == Constants.isAuthedKey else { return }
		
		Task(priority: .utility) { @MainActor in
			let isAuthed = value(forKey: key) ?? false
			
			NotificationCenter.default.post(
				name: .authStateChanged,
				object: nil,
				userInfo: [Constants.isAuthedKey : isAuthed]
			)
			print("\nAuth notification sent: \(isAuthed)")
		}
	}
}
