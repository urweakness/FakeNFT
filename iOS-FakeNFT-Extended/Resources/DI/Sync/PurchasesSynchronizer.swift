//
//  PurchasesSynchronizer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 20.01.2026.
//


protocol PurchasesSynchronizerProtocol: Sendable, Synchronizable {
	var remoteProvider: PurchasedRequestableProvider { get }
	var localProvider: ManagableDBProtocol { get }
}

struct PurchasesSynchronizer: PurchasesSynchronizerProtocol {
	let remoteProvider: PurchasedRequestableProvider
	let localProvider: ManagableDBProtocol
	
	func synchronize() async throws {
		let remote = try await Set(remoteProvider.getPurchasedIDs())
		let local = try await Set(localProvider.getOwnedNFTIDs())
		
		let adding = Array(remote.subtracting(local))
		let removing = Array(local.subtracting(remote))
		
		guard !adding.isEmpty || !removing.isEmpty else { return }
		try await localProvider.syncOwned((adding: adding, removing: removing))
	}
}
