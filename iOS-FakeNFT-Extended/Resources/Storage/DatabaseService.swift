//
//  DatabaseService.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 13.01.2026.
//

import SwiftData
import Foundation

enum DBError: Error {
	case notFound
}

let globalModelContainer: ModelContainer = {
	let schema = Schema([
		CurrencyEntity.self,
		ProfileEntity.self,
		NFTEntity.self,
		CartItem.self,
		OwnedItem.self,
		FavoriteItem.self
	])
	let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
	
	do {
		return try ModelContainer(for: schema, configurations: [configuration])
	} catch {
		fatalError("Could not create ModelContainer: \(error)")
	}
}()

protocol StringIDModel: PersistentModel, Identifiable where ID == String {
	init(id: String)
}

protocol CurrenciesDBProvider: Sendable, Actor {
	func getCurrencies() async throws -> [CurrencyResponse]
	func syncCurrencies(adding: [CurrencyResponse], removingByIDs: [String]) async throws
	func updateExistingCurrencies(_ currencies: [CurrencyResponse]) async throws
}

protocol ProfileDBProvider: Sendable, Actor {
	func getProfile() async throws -> ProfileResponse?
	func syncProfile(_ payload: ProfileResponse) async throws
}

protocol OrderDBProvider: Sendable, Actor {
	func syncCart(_ data: (adding: [String], removing: [String])) async throws
	func clearCartNFTs() async throws
//	func getInCartNFTs(
//		pagination: (page: Int, size: Int)?,
//		sortBy: [SortDescriptor<NFTEntity>]?
//	) async throws -> [NFTResponse]
	func getCartItemIDs() throws -> [String]
	func isOwned(nftID: String) async -> Bool
	func isFavorite(nftID: String) async -> Bool
}

//extension OrderDBProvider {
//	func getInCartNFTs(
//		pagination: (page: Int, size: Int)? = nil,
//		sortBy: [SortDescriptor<NFTEntity>]? = nil
//	) async throws -> [NFTResponse] {
//		try await self.getInCartNFTs(pagination: pagination, sortBy: sortBy)
//	}
//}

protocol BaseDBProtocol: Sendable, Actor {
	func saveNFTs(_ dtos: [NFTResponse]) async throws
	func getNFT(by id: String) async throws -> NFTResponse
	func getNFTs(by ids: [String]) async throws -> [NFTResponse]
}

protocol ManagableDBProtocol: Sendable, Actor {
	func setFavouriteState(nftID: String, isFavourite: Bool) async throws
	func setCartState(nftID: String, isInCart: Bool) async throws
	func addToPurchased(nftID: String) async throws
	
//	func getFavorites(
//		pagination: (page: Int, size: Int)?,
//		sortBy: [SortDescriptor<NFTEntity>]?
//	) async throws -> [NFTResponse]
//	
//	func getOwnedNFTs(
//		pagination: (page: Int, size: Int)?,
//		sortBy: [SortDescriptor<NFTEntity>]?
//	) async throws -> [NFTResponse]
//	
//	func getInCartNFTs(
//		pagination: (page: Int, size: Int)?,
//		sortBy: [SortDescriptor<NFTEntity>]?
//	) async throws -> [NFTResponse]
	func getCartItemIDs() throws -> [String]
	func getFavoritesIDs() throws -> [String]
	func getOwnedNFTIDs() throws -> [String]
	
	func syncCart(_ data: (adding: [String], removing: [String])) async throws
	func syncOwned(_ data: (adding: [String], removing: [String])) async throws
	func syncFavorites(_ data: (adding: [String], removing: [String])) async throws
}

//extension ManagableDBProtocol {
//	func getFavorites(
//		pagination: (page: Int, size: Int)? = nil,
//		sortBy: [SortDescriptor<NFTEntity>]? = nil
//	) async throws -> [NFTResponse] {
//		try await self.getFavorites(pagination: pagination, sortBy: sortBy)
//	}
//	
//	func getOwnedNFTs(
//		pagination: (page: Int, size: Int)? = nil,
//		sortBy: [SortDescriptor<NFTEntity>]? = nil
//	) async throws -> [NFTResponse] {
//		try await self.getOwnedNFTs(pagination: pagination, sortBy: sortBy)
//	}
//	
//	func getInCartNFTs(
//		pagination: (page: Int, size: Int)? = nil,
//		sortBy: [SortDescriptor<NFTEntity>]? = nil
//	) async throws -> [NFTResponse] {
//		try await self.getInCartNFTs(pagination: pagination, sortBy: sortBy)
//	}
//}

protocol DatabaseServiceProtocol: Sendable, Actor, BaseDBProtocol, OrderDBProvider, ManagableDBProtocol, ProfileDBProvider, CurrenciesDBProvider {}

@ModelActor
actor DatabaseService: DatabaseServiceProtocol {}

// MARK: - DatabaseService Extensions
// --- NFT update ---
extension DatabaseService {
	func saveNFTs(_ dtos: [NFTResponse]) throws {
		let ids = dtos.map(\.id)
		
		let predicate = #Predicate<NFTEntity> { ids.contains($0.id) }
		let descriptor = FetchDescriptor(predicate: predicate)
		let existingNFTs = try modelContext.fetch(descriptor)
		
		let existingMap = Dictionary(uniqueKeysWithValues: existingNFTs.map { ($0.id, $0)})
		
		for (index, dto) in dtos.enumerated() {
			if let existing = existingMap[dto.id] {
				existing.update(from: dto)
			} else {
				let new = NFTEntity(from: dto)
				modelContext.insert(new)
			}
			
			// heavy batch save
			if index % 1000 == 0 {
				try modelContext.save()
			}
		}
		
		try modelContext.save()
	}
}

// --- state changes ---
extension DatabaseService {
	func setFavouriteState(nftID: String, isFavourite: Bool) throws {
		let predicate = #Predicate<FavoriteItem> { $0.id == nftID }
		
		if isFavourite {
			if try !exists(predicate: predicate) {
				let new = FavoriteItem(id: nftID)
				modelContext.insert(new)
			}
		} else {
			try modelContext.delete(
				model: FavoriteItem.self,
				where: predicate
			)
		}

		try modelContext.save()
	}
	
	func setCartState(nftID: String, isInCart: Bool) throws {
		let predicate = #Predicate<CartItem> { $0.id == nftID }
		
		if isInCart {
			if try !exists(predicate: predicate) {
				let new = CartItem(id: nftID)
				modelContext.insert(new)
			}
		} else {
			try modelContext.delete(
				model: CartItem.self,
				where: predicate
			)
		}

		try modelContext.save()
	}

	func addToPurchased(nftID: String) throws {
		let predicate = #Predicate<OwnedItem> { $0.id == nftID }
		
		if try !exists(predicate: predicate) {
			let new = OwnedItem(id: nftID)
			modelContext.insert(new)
		}
		
		try modelContext.save()
	}
	
	func clearCartNFTs() throws {
		try modelContext.delete(model: CartItem.self)
		try modelContext.save()
	}
	
	func updateExistingCurrencies(_ currencies: [CurrencyResponse]) async throws {
		let ids = currencies.map(\.id)
		
		let descriptor = FetchDescriptor<CurrencyEntity>(
			predicate: #Predicate { ids.contains($0.id) }
		)
		
		let entities = try modelContext.fetch(descriptor)
		
		let dtoMap = Dictionary(uniqueKeysWithValues: currencies.map { ($0.id, $0) })
		
		for entity in entities {
			if let dto = dtoMap[entity.id] {
				entity.update(with: dto)
			}
		}
		
		try modelContext.save()
	}
}

// --- by ID checkers ---
extension DatabaseService {
	func isOwned(nftID: String) async -> Bool {
		let exists = try? exists(predicate: #Predicate<OwnedItem> { $0.id == nftID })
		return exists ?? false
	}
	func isFavorite(nftID: String) async -> Bool {
		let exists = try? exists(predicate: #Predicate<FavoriteItem> { $0.id == nftID })
		return exists ?? false
	}
}

// --- syncers ---
extension DatabaseService {
	func syncProfile(_ payload: ProfileResponse) throws {
		try modelContext.delete(model: ProfileEntity.self)
		
		let model = ProfileEntity(from: payload)
		modelContext.insert(model)
		
		try modelContext.save()
	}
	
	func syncCurrencies(adding: [CurrencyResponse], removingByIDs: [String]) async throws {
		if !removingByIDs.isEmpty {
			try modelContext.delete(
				model: CurrencyEntity.self,
				where: #Predicate { removingByIDs.contains($0.id) }
			)
		}
		
		adding.forEach {
			let model = CurrencyEntity(from: $0)
			modelContext.insert(model)
		}
		
		try modelContext.save()
	}
	
	func syncCart(_ data: (adding: [String], removing: [String])) throws {
		try sync(data, on: CartItem.self)
	}
	
	func syncOwned(_ data: (adding: [String], removing: [String])) throws {
		try sync(data, on: OwnedItem.self)
	}
	
	func syncFavorites(_ data: (adding: [String], removing: [String])) throws{
		try sync(data, on: FavoriteItem.self)
	}
	
	private func sync<T: StringIDModel>(
		_ data: ([String], [String]),
		on modelType: T.Type
	) throws {
		let (adding, removing) = data
		
		if !removing.isEmpty {
			try modelContext.delete(
				model: T.self,
				where: #Predicate { removing.contains($0.id) }
			)
		}
		
		adding.forEach {
			let model = T(id: $0)
			modelContext.insert(model)
		}
		
		try modelContext.save()
	}
}

// --- getters ---
extension DatabaseService {
	func getCartItemIDs() throws -> [String] {
		let descriptor = FetchDescriptor<CartItem>()
		return try modelContext.fetch(descriptor).map(\.id)
	}
	
	func getFavoritesIDs() throws -> [String] {
		let descriptor = FetchDescriptor<FavoriteItem>()
		return try modelContext.fetch(descriptor).map(\.id)
	}
	
	func getOwnedNFTIDs() throws -> [String] {
		let descriptor = FetchDescriptor<OwnedItem>()
		return try modelContext.fetch(descriptor).map(\.id)
	}
}

// --- getters ---
extension DatabaseService {
	func getNFT(by id: String) throws -> NFTResponse {
		guard
			let model = try fetchNFTEntities(by: [id]).first
		else { throw DBError.notFound }
		
		return model.toDTO
	}
	
	func getNFTs(by ids: [String]) throws -> [NFTResponse] {
		try fetchNFTEntities(by: ids).map(\.toDTO)
	}
	
	func getFavorites(
		pagination: (page: Int, size: Int)? = nil,
		sortBy: [SortDescriptor<NFTEntity>]? = nil
	) throws -> [NFTResponse] {
		try fetchNFTs(
			byIDsFrom: FavoriteItem.self,
			pagination: pagination,
			sortBy: sortBy
		)
	}
	
	func getProfile() throws -> ProfileResponse? {
		var desciptor = FetchDescriptor<ProfileEntity>()
		desciptor.fetchLimit = 1
		return try modelContext.fetch(desciptor).first?.toDTO
	}
	
	func getCurrencies() async throws -> [CurrencyResponse] {
		let descriptor = FetchDescriptor<CurrencyEntity>()
		return try modelContext.fetch(descriptor).map(\.toDTO)
	}
	
	func getOwnedNFTs(
		pagination: (page: Int, size: Int)? = nil,
		sortBy: [SortDescriptor<NFTEntity>]? = nil
	) throws -> [NFTResponse] {
		try fetchNFTs(
			byIDsFrom: OwnedItem.self,
			pagination: pagination,
			sortBy: sortBy
		)
	}
	
	func getInCartNFTs(
		pagination: (page: Int, size: Int)? = nil,
		sortBy: [SortDescriptor<NFTEntity>]? = nil
	) throws -> [NFTResponse] {
		try fetchNFTs(
			byIDsFrom: CartItem.self,
			pagination: pagination,
			sortBy: sortBy
		)
	}
}

// --- helpers ---
private extension DatabaseService {
	func exists<T: PersistentModel>(predicate: Predicate<T>) throws -> Bool {
		var descriptor = FetchDescriptor(predicate: predicate)
		descriptor.fetchLimit = 1
		
		return try modelContext.fetchCount(descriptor) > 0
	}
}

// --- fetchers ---
extension DatabaseService {
	func fetchNFTs<T: PersistentModel>(
		byIDsFrom modelType: T.Type,
		pagination: (page: Int, size: Int)?,
		sortBy: [SortDescriptor<NFTEntity>]?
	) throws -> [NFTResponse] where T: Identifiable, T.ID == String {
		let fromDescriptor = FetchDescriptor<T>()
		let fromIDs = try modelContext.fetch(fromDescriptor).map(\.id)
		
		guard !fromIDs.isEmpty else { return [] }
		
		let predicate = #Predicate<NFTEntity> { fromIDs.contains($0.id) }
		
		var descriptor = FetchDescriptor(predicate: predicate)
		
		descriptor.sortBy = sortBy ?? []
		
		if let pagination {
			descriptor.fetchLimit = pagination.size
			descriptor.fetchOffset = pagination.page * pagination.size
		}
		
		return try modelContext.fetch(descriptor).map(\.toDTO)
	}
	
	func fetchNFTEntities(by ids: [String]) throws -> [NFTEntity] {
		let uniqueIDs = Set(ids)
		guard !uniqueIDs.isEmpty else { return [] }
		
		let predicate = #Predicate<NFTEntity> { uniqueIDs.contains($0.id) }
		let descriptor = FetchDescriptor(predicate: predicate)
		
		let results = try modelContext.fetch(descriptor)
		
		if results.isEmpty {
			throw DBError.notFound
		}
		
		return results
	}
}

#warning("TODO: implement other DBError cases with missing and found if needed")






actor MockDatabaseService: DatabaseServiceProtocol {
	private var nfts = [NFTResponse]()
	private var cart: Set<String> = Set((0..<8).map { _ in "nft_\(Int.random(in: 0..<20))" })
	private var favorites: Set<String> = Set((0..<8).map { _ in "nft_\(Int.random(in: 0..<20))" })
	private var purchased: Set<String> = Set((0..<8).map { _ in "nft_\(Int.random(in: 0..<20))" })
	private var profile: ProfileResponse?
	private var currencies = [CurrencyResponse]()
	
	func saveNFTs(_ dtos: [NFTResponse]) throws {
		nfts.append(contentsOf: dtos)
	}

	func getNFT(by id: String) throws -> NFTResponse {
		if let nft = nfts.first(where: { $0.id == id }) {
			return nft
		} else {
			throw DBError.notFound
		}
	}

	func getNFTs(by ids: [String]) throws -> [NFTResponse] {
		nfts.filter { ids.contains($0.id) }
	}

	func syncCart(_ data: (adding: [String], removing: [String])) throws {
		cart.formUnion(data.adding)
		cart.subtract(data.removing)
	}

	func clearCartNFTs() async throws {
		cart = []
	}

	func getCartItemIDs() throws -> [String] {
		Array(cart)
	}

	func setFavouriteState(nftID: String, isFavourite: Bool) async throws {
		if isFavourite {
			favorites.insert(nftID)
		} else {
			favorites.remove(nftID)
		}
	}

	func setCartState(nftID: String, isInCart: Bool) async throws {
		if isInCart {
			cart.insert(nftID)
		} else {
			cart.remove(nftID)
		}
	}

	func addToPurchased(nftID: String) async throws {
		purchased.insert(nftID)
	}

	func getFavoritesIDs() throws -> [String] {
		Array(favorites)
	}

	func getOwnedNFTIDs() throws -> [String] {
		Array(purchased)
	}

	func syncOwned(_ data: (adding: [String], removing: [String])) async throws {
		purchased.formUnion(data.adding)
		purchased.subtract(data.removing)
	}

	func syncFavorites(_ data: (adding: [String], removing: [String])) async throws {
		favorites.formUnion(data.adding)
		favorites.subtract(data.removing)
	}

	func getProfile() async throws -> ProfileResponse? {
		profile
	}

	func syncProfile(_ payload: ProfileResponse) async throws {
		profile = payload
	}

	func getCurrencies() async throws -> [CurrencyResponse] {
		currencies
	}

	func syncCurrencies(adding: [CurrencyResponse], removingByIDs: [String]) async throws {
		currencies.append(contentsOf: adding)
		currencies.removeAll(where: { removingByIDs.contains($0.id) })
	}

	func updateExistingCurrencies(_ currencies: [CurrencyResponse]) async throws {
		currencies.forEach { currency in
			if let index = self.currencies.firstIndex(where: { $0.id == currency.id }) {
				self.currencies[index] = currency
			}
		}
	}
	
	func isOwned(nftID: String) async -> Bool {
		purchased.contains(nftID)
	}
	func isFavorite(nftID: String) async -> Bool {
		favorites.contains(nftID)
	}
}
