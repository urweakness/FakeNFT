//
//  AppContainer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 03.12.2025.
//

struct AppContainer: Sendable {
	let apiService: APIClientProtocol
	let dbService: DatabaseServiceProtocol
	
	init(apiService: APIClientProtocol, dbService: DatabaseServiceProtocol) {
		self.apiService = apiService
		self.dbService = dbService
	}
}

// MARK: - AppContainer Extensions
// --- mocks ---
extension AppContainer {
	@MainActor
	static var debugMock: Self {
		.init(
			apiService: APIClient(config: .debug), // debug realization
			dbService: DatabaseService(modelContainer: globalModelContainer) // debug realization
		)
	}
	
	@MainActor
	static var prodMock: Self {
		.init(
			apiService: APIClient(config: .prod), // prod realization
			dbService: DatabaseService(modelContainer: globalModelContainer) // prod realization
		)
	}
}

// --- helpers ---
extension AppContainer {
	func makeNFTManagerDIContainer() -> NFTManagableDIProtocol {
		NFTManager(
			provider: apiService,
			storage: dbService
		)
	}
}

// --- builders ---
extension AppContainer {
	func makeSyncableDIContainer() -> SynchronizableDIProtocol {
		SynchronizableDI(
			cartSyncer: CartSynchronizer(
				remoteProvider: apiService,
				localProvider: dbService
			),
			favoritesSyncer: FavoritesSynchronizer(
				remoteProvider: apiService,
				localProvider: dbService
			),
			purchasesSyncer: PurchasesSynchronizer(
				remoteProvider: apiService,
				localProvider: dbService
			),
			profileSyncer: ProfileSynchronizer(
				remoteProvider: apiService,
				localProvider: dbService
			),
			currenciesSyncer: CurrenciesSynchronizer(
				remoteProvider: apiService,
				localProvider: dbService
			)
		)
	}
	
	func makeCatalogDIContainer() -> CatalogDIContainerProtocol {
		CatalogDIContainer(
			provider: apiService,
			nftManager: makeNFTManagerDIContainer()
		)
	}
	
	func makeCartDIContainer() -> CartDIContainerProtocol {
		CartDIContainer(
			provider: apiService,
			storage: dbService
		)
	}
	
	func makeStatisticsDIContainer() -> StatisticsDIContainerProtocol {
		StatisticsDIContainer(provider: apiService)
	}
	
	func makeSettingsDIContainer() -> SettingsDIContainerProtocol {
		SettingsDIContainer()
	}
	
	func makeProfileDIContainer() -> ProfileDIContainerProtocol {
		ProfileDIContainer(provider: apiService)
	}
	
	func makeNFTDetailDIContainer() -> NFTDetailDIContainerProtocol {
		NFTDetailDIContainer(
			provider: apiService,
			nftManager: makeNFTManagerDIContainer()
		)
	}
	
	func makeAuthDIContainer() -> AuthDIContainerProtocol {
		AuthDIContainer(
			provider: apiService
		)
	}
	
	func makePaymentDIContainer() -> PaymentDIContainerProtocol {
		PaymentDIContainer(provider: apiService, storage: dbService)
	}
}

#warning("TODO: deduplicate same requests for hight load Thundering Herd")



protocol NFTManagableDIProtocol: Sendable {
	var provider: NFTManagableAPIProvider { get }
	var storage: ManagableDBProtocol & BaseDBProtocol & OrderDBProvider { get }
}

struct NFTManager: NFTManagableDIProtocol {
	let provider: NFTManagableAPIProvider
	let storage: ManagableDBProtocol & BaseDBProtocol & OrderDBProvider

	func getCartNFTs() async throws -> [NFTResponse] {
		let ids = try await storage.getCartItemIDs()
		return try await storage.getNFTs(by: ids)
	}

	func getFavoritesNFTs() async throws -> [NFTResponse] {
		let ids = try await storage.getFavoritesIDs()
		return try await storage.getNFTs(by: ids)
	}

	func addFavoriteNFT(id: String) async throws {
		try await provider.addFavoriteID(id: id)
		try await storage.setFavouriteState(nftID: id, isFavourite: true)
	}

	func addOrderNFTID(id: String) async throws {
		try await provider.addOrderNFTID(id: id)
		try await storage.setCartState(nftID: id, isInCart: true)
	}

	func removeOrderNFTID(id: String) async throws {
		try await provider.removeOrderNFTID(id: id)
		try await storage.setCartState(nftID: id, isInCart: false)
	}

	func removeFavoriteID(id: String) async throws {
		try await provider.removeFavoriteID(id: id)
		try await storage.setFavouriteState(nftID: id, isFavourite: false)
	}

	func getPurchased() async throws -> [NFTResponse] {
		let ids = try await storage.getOwnedNFTIDs()
		return try await storage.getNFTs(by: ids)
	}
}



protocol AuthDIContainerProtocol: Sendable {
	var provider: AuthAPIProvider { get }
}

struct AuthDIContainer: AuthDIContainerProtocol {
	let provider: AuthAPIProvider
}



protocol CatalogDIContainerProtocol: Sendable {
	var provider: CatalogAPIProvider { get }
	var nftManager: NFTManagableDIProtocol { get }
}

struct CatalogDIContainer: CatalogDIContainerProtocol {
	let provider: CatalogAPIProvider
	let nftManager: NFTManagableDIProtocol
}






protocol CartDIContainerProtocol: Sendable {
	var provider: OrderAPIProvider & NFTGetterProvider { get }
	var storage: OrderDBProvider & BaseDBProtocol { get }
	
	func getNFT(by id: String) async throws -> NFTResponse
	func getCart() async throws -> [String]
	func getCartNFTs() async throws -> [NFTResponse]
	
	func isOwned(id: String) async -> Bool
	func isFavorite(id: String) async -> Bool
}

struct CartDIContainer: CartDIContainerProtocol {
	let provider: OrderAPIProvider & NFTGetterProvider
	let storage: OrderDBProvider & BaseDBProtocol
	
	func getCart() async throws -> [String] {
		let ids = try await storage.getCartItemIDs()
		return ids
	}
	
	func getCartNFTs() async throws -> [NFTResponse] {
		let ids = try await storage.getCartItemIDs()
		return try await storage.getNFTs(by: ids)
	}
	
	func getNFT(by id: String) async throws -> NFTResponse {
		return try await provider.getNFT(id: id)
	}
	
	func isOwned(id: String) async -> Bool {
		await storage.isOwned(nftID: id)
	}
	
	func isFavorite(id: String) async -> Bool {
		await storage.isFavorite(nftID: id)
	}
}






protocol StatisticsDIContainerProtocol: Sendable {
	var provider: UsersAPIProvicer { get }
}

struct StatisticsDIContainer: StatisticsDIContainerProtocol {
	let provider: UsersAPIProvicer
}






protocol NFTDetailDIContainerProtocol: Sendable {
	var provider: NFTManagableAPIProvider & CurrenciesAPIProvider & UsersAPIProvicer { get }
	var nftManager: NFTManagableDIProtocol { get }
}

struct NFTDetailDIContainer: NFTDetailDIContainerProtocol {
	let provider: NFTManagableAPIProvider & CurrenciesAPIProvider & UsersAPIProvicer
	let nftManager: NFTManagableDIProtocol
}



protocol PaymentDIContainerProtocol: Sendable {
	var provider: CurrenciesAPIProvider { get }
	var storage: CurrenciesDBProvider { get }
	
	func getCurrencies() async throws -> [CurrencyResponse]
}

struct PaymentDIContainer: PaymentDIContainerProtocol {
	let provider: CurrenciesAPIProvider
	let storage: CurrenciesDBProvider
	
	func getCurrencies() async throws -> [CurrencyResponse] {
		return try await storage.getCurrencies()
	}
}



protocol SettingsDIContainerProtocol: Sendable {}
struct SettingsDIContainer: SettingsDIContainerProtocol {}





protocol ProfileDIContainerProtocol: Sendable {
	var provider: ProfileAPIProvider { get }
}

struct ProfileDIContainer: ProfileDIContainerProtocol {
	let provider: ProfileAPIProvider
}
