//
//  CartSynchronizer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 20.01.2026.
//

import Foundation

protocol CartSynchronizerProtocol: Sendable, Synchronizable {
	var remoteProvider: OrderRequestableProvider { get }
	var localProvider: ManagableDBProtocol { get }
}

struct CartSynchronizer: CartSynchronizerProtocol {
	let remoteProvider: OrderRequestableProvider
	let localProvider: ManagableDBProtocol
	
	func synchronize() async throws {
		let remote = try await Set(remoteProvider.getCart().nftsIDs)
		let local = try await Set(localProvider.getCartItemIDs())
		
		let adding = Array(remote.subtracting(local))
		let removing = Array(local.subtracting(remote))
		
		guard !adding.isEmpty || !removing.isEmpty else { return }
		try await localProvider.syncCart((adding: adding, removing: removing))
		
		NotificationCenter.default.post(
			name: .cartDidUpdate,
			object: nil,
			userInfo: [
				BackgroundUpdateKey.cart(.removal) : removing,
				BackgroundUpdateKey.cart(.adding) : adding
			]
		)
	}
}
