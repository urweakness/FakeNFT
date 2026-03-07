//
//  FavoritesSynchronizer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 20.01.2026.
//


protocol FavoritesSynchronizerProtocol: Sendable, Synchronizable {
	var remoteProvider: FavoritesRequestableProvider { get }
	var localProvider: ManagableDBProtocol { get }
}

struct FavoritesSynchronizer: FavoritesSynchronizerProtocol {
	let remoteProvider: FavoritesRequestableProvider
	let localProvider: ManagableDBProtocol
	
	func synchronize() async throws {
		let remote = try await Set(remoteProvider.getFavoritesIDs())
		let local = try await Set(localProvider.getFavoritesIDs())
		
		let adding = Array(remote.subtracting(local))
		let removing = Array(local.subtracting(remote))
		
		guard !adding.isEmpty || !removing.isEmpty else { return }
		try await localProvider.syncFavorites((adding: adding, removing: removing))
	}
}
