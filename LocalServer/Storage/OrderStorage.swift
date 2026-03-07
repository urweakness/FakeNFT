//
//  OrderStorage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

import Foundation

final class OrderStorage: @unchecked Sendable {
	private(set) var order: OrderResponse = .init(nftsIDs: [], id: UUID().uuidString)
	
	func updateOrder(applying nftsIDs: [String], isDebug: Bool) {
		let trimmed = Array(Set(nftsIDs))
		let updates = Array(Set(order.nftsIDs).union(trimmed))
		order = .init(nftsIDs: updates, id: order.id)
		
		guard !isDebug else { return }
		UserDefaults.standard.set(updates, forKey: MockPersistenceKeys.cart)
	}
	
	func updateOrder(removing nftsIDs: [String], isDebug: Bool) {
		let trimmed = Array(Set(nftsIDs))
		let updates = order.nftsIDs.filter { !trimmed.contains($0) }
		order = .init(nftsIDs: updates, id: order.id)
		
		guard !isDebug else { return }
		UserDefaults.standard.set(updates, forKey: MockPersistenceKeys.cart)
	}
	
	func onSuccessPayment(isDebug: Bool) {
		order = .init(nftsIDs: [], id: UUID().uuidString)
		
		guard !isDebug else { return }
		UserDefaults.standard.removeObject(forKey: MockPersistenceKeys.cart)
	}
	
	func restoreFromBackup() {
		let savedCart = UserDefaults.standard.stringArray(forKey: MockPersistenceKeys.cart) ?? []
		order = .init(nftsIDs: savedCart, id: order.id)
	}
}
