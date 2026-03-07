//
//  APIClient.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 03.12.2025.
//

//	@MainActor private let monitor = NetworkMonitor.shared

protocol APIClientProtocol: OrderRequestableProvider, FavoritesRequestableProvider, PurchasedRequestableProvider, ProfileRequestableProvider, CurrenciesRequestableProvider, CatalogAPIProvider, CurrenciesAPIProvider, OrderAPIProvider, ProfileAPIProvider, UsersAPIProvicer, NFTManagableAPIProvider, AuthAPIProvider, NFTGetterProvider {
}

struct APIClient: APIClientProtocol {
	private let api: NetworkClient
	private let config: AppConfiguration

	init(api: NetworkClient = DefaultNetworkClient(), config: AppConfiguration) {
		self.api = api
		self.config = config
	}
}

// MARK: - ObservedNetworkClient Extensions
// --- private helpers ---
private extension APIClient {
	func fetch<T: Decodable & Sendable, R: NetworkRequestProtocol>(_ request: R) async throws -> T {
		try await api.send(T.self, request: request)
	}

	func fetch<R: NetworkRequestProtocol>(_ request: R) async throws {
		let _ :Void = try await api.send(request: request)
	}
}

// --- nft collections ---
extension APIClient {
	func getCollectionsIDs(payload: RequestPayload) async throws -> CatalogCollectionResponse {
		let request = GetCollectionsIDsRequest(payload: payload, config: config)
		return try await fetch(request)
	}
	
	func getCollection(by id: String) async throws -> CatalogCollectionItemResponse {
		let request = GetCollectionByIDRequest(id: id, config: config)
		return try await fetch(request)
	}
}

// --- currencies ---
extension APIClient {
	func getCurrency(by id: String) async throws -> CurrencyResponse {
		let request = GetCurrencyByIDRequest(id: id, config: config)
		return try await fetch(request)
	}

	func getCurrencies(payload: RequestPayload) async throws -> CurrenciesResponse {
		let request = GetCurrenciesRequest(payload: payload, config: config)
		return try await fetch(request)
	}
}

// --- payment ---
extension APIClient {
	func tokenize(payload: CardDetails) async throws -> TokenizationResponse {
		let request = TokenizeRequest(payload: payload, config: config)
		return try await fetch(request)
	}
	
	func pay(payload: PaymentConfirmPayload) async throws -> PayResponse {
		let request = PayRequest(payload: payload, config: config)
		return try await fetch(request)
	}
	
	func setPaymentCurrency(id: String) async throws -> CurrencySetResponse {
		let request = SetCurrencyByIDRequest(id: id, config: config)
		return try await fetch(request)
	}
}

// --- order ---
extension APIClient {
	func getCart() async throws -> OrderResponse {
		let request = GetOrderRequest(config: config)
		return try await fetch(request)
	}

	func addOrderNFTID(id: String) async throws {
		let request = PostNFTIDToOrderRequest(id: id, config: config)
		try await fetch(request)
	}

	func removeOrderNFTID(id: String) async throws {
		let request = RemoveNFTIDFromOrderRequest(id: id, config: config)
		try await fetch(request)
	}
}

// --- profile ---
extension APIClient {
	func getProfile() async throws -> ProfileResponse {
		let request = GetProfileRequest(config: config)
		return try await fetch(request)
	}
	
	func updateProfile(payload: ProfileResponse) async throws -> ProfileResponse {
		let request = UpdateProfileRequest(payload: payload, config: config)
		return try await fetch(request)
	}
}

// --- users ---
extension APIClient {
	func getUsers(payload: RequestPayload) async throws -> UserListResponse {
		let request = GetUsersRequest(payload: payload, config: config)
		return try await fetch(request)
	}
	
	func getUser(id: String) async throws -> UserListItemResponse {
		let request = GetUserByIDRequest(id: id, config: config)
		return try await fetch(request)
	}
}

// --- nft manage ---
extension APIClient {
	func addFavoriteID(id: String) async throws {
		let request = PostFavoriteIDRequest(id: id, config: config)
		try await fetch(request)
	}

	func removeFavoriteID(id: String) async throws {
		let request = RemoveFavoriteIDRequest(id: id, config: config)
		try await fetch(request)
	}

	func getPurchasedIDs() async throws -> [String] {
		let request = GetPurchasedIDsRequest(config: config)
		return try await fetch(request)
	}

	func getFavoritesIDs() async throws -> [String] {
		let request = GetFavouritesIDsRequest(config: config)
		return try await fetch(request)
	}
	
	func getNFT(id: String) async throws -> NFTResponse {
		let request = GetNFTByIDRequest(id: id, config: config)
		return try await fetch(request)
	}
}

// --- auth ---
extension APIClient {
	func authorize(with phoneNumber: String) async throws -> AuthorizationResponse {
		let request = AuthorizationRequest(
			phoneNumber: phoneNumber,
			config: config
		)
		return try await fetch(request)
	}
	
	func confirmOTP(
		_ otp: String,
		with phoneNumber: String,
		using requestId: String
	) async throws -> OTPAuthorizationResponse {
		let request = OTPAuthorizationRequest(
			otp: otp,
			phoneNumber: phoneNumber,
			requestId: requestId,
			config: config
		)
		return try await fetch(request)
	}
	
	func logout(with accessToken: String) async throws {
		let request = LogoutRequest(accessToken: accessToken, config: config)
		return try await fetch(request)
	}
}

protocol CurrenciesRequestableProvider: Sendable {
	func getCurrencies(payload: RequestPayload) async throws -> CurrenciesResponse
	func getCurrency(by id: String) async throws -> CurrencyResponse
}

protocol ProfileRequestableProvider: Sendable {
	func getProfile() async throws -> ProfileResponse
}

protocol OrderRequestableProvider: Sendable {
	func getCart() async throws -> OrderResponse
}

protocol FavoritesRequestableProvider: Sendable {
	func getFavoritesIDs() async throws -> [String]
}

protocol PurchasedRequestableProvider: Sendable {
	func getPurchasedIDs() async throws -> [String]
}

protocol CatalogAPIProvider: Sendable {
	func getCollectionsIDs(payload: RequestPayload) async throws -> CatalogCollectionResponse
	func getCollection(by id: String) async throws -> CatalogCollectionItemResponse
}

protocol NFTManagableAPIProvider: Sendable {
	func getNFT(id: String) async throws -> NFTResponse
	func getCart() async throws -> OrderResponse
	func getFavoritesIDs() async throws -> [String]
	func addFavoriteID(id: String) async throws
	func addOrderNFTID(id: String) async throws
	func removeOrderNFTID(id: String) async throws
	func removeFavoriteID(id: String) async throws
	func getPurchasedIDs() async throws -> [String]
}

protocol CurrenciesAPIProvider: Sendable {
	func getCurrencies(payload: RequestPayload) async throws -> CurrenciesResponse
	func getCurrency(by id: String) async throws -> CurrencyResponse
	func setPaymentCurrency(id: String) async throws -> CurrencySetResponse
}

protocol OrderAPIProvider: Sendable {
	func getCart() async throws -> OrderResponse
	func removeOrderNFTID(id: String) async throws
	func tokenize(payload: CardDetails) async throws -> TokenizationResponse
	func pay(payload: PaymentConfirmPayload) async throws -> PayResponse
}

protocol ProfileAPIProvider: Sendable {
	func getProfile() async throws -> ProfileResponse
	func updateProfile(payload: ProfileResponse) async throws -> ProfileResponse
}

protocol UsersAPIProvicer: Sendable {
	func getUsers(payload: RequestPayload) async throws -> UserListResponse
	func getUser(id: String) async throws -> UserListItemResponse
}

protocol AuthAPIProvider: Sendable {
	func authorize(with phoneNumber: String) async throws -> AuthorizationResponse
	func confirmOTP(
		_ otp: String,
		with phoneNumber: String,
		using requestId: String
	) async throws -> OTPAuthorizationResponse
	func logout(with accessToken: String) async throws
}

protocol NFTGetterProvider: Sendable {
	func getNFT(id: String) async throws -> NFTResponse
}
