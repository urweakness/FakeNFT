//
//  ServerDI.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import Foundation

struct ServerDI {
	let authManager: AuthorizationManager
	let collectionsManager: CollectionsManager
	let nftManager: NFTManager
	let currenciesManager: CurrenciesManager
	let orderManager: OrderManager
	let paymentManager: PaymentManager
	let profileManager: ProfileManager
	let usersManager: UsersManager
	
	init(encoder: JSONEncoder, decoder: JSONDecoder) {
		authManager = .init(
			encoder: encoder,
			decoder: decoder
		)
		collectionsManager = CollectionsManager(encoder: encoder)
		nftManager = NFTManager(encoder: encoder, decoder: decoder)
		currenciesManager = CurrenciesManager(encoder: encoder)
		orderManager = OrderManager(encoder: encoder)
		paymentManager = PaymentManager(encoder: encoder, decoder: decoder)
		profileManager = ProfileManager(encoder: encoder, decoder: decoder)
		usersManager = UsersManager(encoder: encoder)
		
		paymentManager.currencyDataSource = currenciesManager
		paymentManager.orderDataSource = orderManager
		paymentManager.nftDelegate = nftManager
		paymentManager.orderDelegate = orderManager
		
		profileManager.restoreFromBackup()
		authManager.restoreUsers()
	}
}

extension ServerDI: RouteBuilderDelegate {
	func getUsersStore() -> ServerUserStore {
		authManager.getUsersStore()
	}
	
	func getJWTManager() -> ServerJWTManager {
		authManager.getJWTManager()
	}
}

protocol RouteBuilderDelegate {
	func getUsersStore() -> ServerUserStore
	func getJWTManager() -> ServerJWTManager
}
