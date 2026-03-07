//
//  SynchronizableDI.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 20.01.2026.
//


protocol SynchronizableDIProtocol: Sendable {
	var cartSyncer: CartSynchronizerProtocol { get }
	var favoritesSyncer: FavoritesSynchronizerProtocol { get }
	var purchasesSyncer: PurchasesSynchronizerProtocol { get }
	var profileSyncer: ProfileSynchronizerProtocol { get }
	var currenciesSyncer: CurrenciesSynchronizerProtocol { get }
}

struct SynchronizableDI: SynchronizableDIProtocol {
	let cartSyncer: CartSynchronizerProtocol
	let favoritesSyncer: FavoritesSynchronizerProtocol
	let purchasesSyncer: PurchasesSynchronizerProtocol
	let profileSyncer: ProfileSynchronizerProtocol
	let currenciesSyncer: CurrenciesSynchronizerProtocol
}
