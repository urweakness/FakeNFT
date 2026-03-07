//
//  LocalServer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 11.01.2026.
//

import Swifter
import Foundation
import os

// MARK: - Local Server
final class LocalServer {
	nonisolated(unsafe) static let shared = LocalServer()
	
	private let server = HttpServer()
	private let encoder: JSONEncoder = {
		let encoder = JSONEncoder()
		encoder.dateEncodingStrategy = .iso8601
		encoder.outputFormatting = .prettyPrinted
		return encoder
	}()
	private let decoder: JSONDecoder = {
		let decoder = JSONDecoder()
		decoder.dateDecodingStrategy = .iso8601
		return decoder
	}()
	
	private let config: AppConfiguration = .debug
	private let dependencies: ServerDI
	
	private init() {
		dependencies = .init(encoder: encoder, decoder: decoder)
		setupRoutes()
	}
	
	func start(otpSendScriptPath: String) {
		do {
			try server.start(8080)
			dependencies.authManager.setOTPSendScriptPath(otpSendScriptPath)
			print("Local server running on http://localhost:8080")
		} catch {
			print("Server launch failed: \(error)")
		}
	}
	
	func stop() {
		server.stop()
	}
}

// MARK: - LocalServer Extensions
// --- Routes ---
private extension LocalServer {
	func setRoute(
		_ endpoint: Endpoint,
		_ baseHandler: @escaping (HttpRequest, String?) -> HttpResponse,
		_ config: AppConfiguration
	) {
		let results = RouteBuilder.build(
			endpoint: endpoint,
			baseHandler: baseHandler,
			dependencies: dependencies,
			config: config
		)
		let fullPath = results.path
		let handler = results.handler
		
		switch endpoint.httpMethod {
		case .GET:
			server.GET[fullPath] = handler
		case .PUT:
			server.PUT[fullPath] = handler
		case .POST:
			server.POST[fullPath] = handler
		case .DELETE:
			server.DELETE[fullPath] = handler
		@unknown default:
			fatalError("Unsupported HTTP method: \(endpoint.httpMethod)")
		}
	}
	
	func setupRoutes() {
		// Log Middleware
		server.middleware.append { req in
			print("[\(req.method)] \(req.path)")
			return nil
		}
		
		for endpoint in Endpoint.allCases {
			let handler: (HttpRequest, String?) -> HttpResponse
			switch endpoint {
			// ===========================
			// MARK: - Auth
			// ===========================
			case .authorizeDebug:
				handler = dependencies.authManager.authorizeDebug
			case .authorizeProd:
				handler = dependencies.authManager.authorizeProd
			case .submitOTPDebug:
				handler = dependencies.authManager.submitOTPDebug
			case .submitOTPProd:
				handler = dependencies.authManager.submitOTPProd
			case .logoutDebug:
				handler = dependencies.authManager.logoutDebug
			case .logoutProd:
				handler = dependencies.authManager.logoutProd
				
			// ===========================
			// MARK: - Collections
			// ===========================
			case .getCollectionsIDsDebug:
				handler = dependencies.collectionsManager.getCollectionsIDsDebug
			case .getCollectionsIDsProd:
				handler = dependencies.collectionsManager.getCollectionsIDsProd
			case .getCollectionDebug:
				handler = dependencies.collectionsManager.getCollectionDebug
			case .getCollectionProd:
				handler = dependencies.collectionsManager.getCollectionProd
			
			// ===========================
			// MARK: - NFT
			// ===========================
			case .getNFTDebug:
				handler = dependencies.nftManager.getNFTDebug
			case .getNFTProd:
				handler = dependencies.nftManager.getNFTProd
			case .getFavoritesIDsDebug:
				handler = dependencies.nftManager.getFavoritesIDsDebug
			case .getFavoritesIDsProd:
				handler = dependencies.nftManager.getFavoritesIDsProd
			case .addFavoriteIDDebug:
				handler = dependencies.nftManager.addFavoriteIDDebug
			case .addFavoriteIDProd:
				handler = dependencies.nftManager.addFavoriteIDProd
			case .removeFavoriteIDDebug:
				handler = dependencies.nftManager.removeFavoriteIDDebug
			case .removeFavoriteIDProd:
				handler = dependencies.nftManager.removeFavoriteIDProd
			case .getPurchasedIDsDebug:
				handler = dependencies.nftManager.getPurchasedIDsDebug
			case .getPurchasedIDsProd:
				handler = dependencies.nftManager.getPurchasedIDsProd
			
				
			// ===========================
			// MARK: - Currencies
			// ===========================
			case .getCurrenciesDebug:
				handler = dependencies.currenciesManager.getCurrenciesIDsDebug
			case .getCurrenciesProd:
				handler = dependencies.currenciesManager.getCurrenciesIDsProd
			case .getCurrencyDebug:
				handler = dependencies.currenciesManager.getCurrencyByIDDebug
			case .getCurrencyProd:
				handler = dependencies.currenciesManager.getCurrencyByIDProd
			
			// ===========================
			// MARK: - Payment
			// ===========================
			case .setPaymentCurrencyDebug:
				handler = dependencies.paymentManager.setPaymentCurrencyDebug
			case .setPaymentCurrencyProd:
				handler = dependencies.paymentManager.setPaymentCurrencyProd
			case .tokenizeDebug:
				handler = dependencies.paymentManager.tokenizeDebug
			case .tokenizeProd:
				handler = dependencies.paymentManager.tokenizeProd
			case .payDebug:
				handler = dependencies.paymentManager.performPaymentDebug
			case .payProd:
				handler = dependencies.paymentManager.performPaymentProd
				
			// ===========================
			// MARK: - Order
			// ===========================
			case .getCartDebug:
				handler = dependencies.orderManager.getOrderDebug
			case .getCartProd:
				handler = dependencies.orderManager.getOrderProd
			case .addOrderNFTIDDebug:
				handler = dependencies.orderManager.addOrderNFTIDDebug
			case .addOrderNFTIDProd:
				handler = dependencies.orderManager.addOrderNFTIDProd
			case .removeOrderNFTIDDebug:
				handler = dependencies.orderManager.removeOrderNFTIDDebug
			case .removeOrderNFTIDProd:
				handler = dependencies.orderManager.removeOrderNFTIDProd
			
				
			// ===========================
			// MARK: - Profile
			// ===========================
			case .getProfileDebug:
				handler = dependencies.profileManager.getProfileDebug
			case .getProfileProd:
				handler = dependencies.profileManager.getProfileProd
			case .updateProfileDebug:
				handler = dependencies.profileManager.updateProfileDebug
			case .updateProfileProd:
				handler = dependencies.profileManager.updateProfileProd
			
			
			// ===========================
			// MARK: - Users
			// ===========================
			case .getUsersDebug:
				handler = dependencies.usersManager.getUsersIDsDebug
			case .getUsersProd:
				handler = dependencies.usersManager.getUsersIDsProd
			case .getUserDebug:
				handler = dependencies.usersManager.getUserByIDDebug
			case .getUserProd:
				handler = dependencies.usersManager.getUserByIDProd
			}
			
			setRoute(endpoint, handler, config)
		}
		
		print("Server routes setted up")
	}
}
