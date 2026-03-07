//
//  NFTManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import os
import Foundation
import Swifter

final class NFTManager {
	private let storage: OSAllocatedUnfairLock<NFTStorage> = {
		let s = NFTStorage()
		s.restoreFromBackup()
		return OSAllocatedUnfairLock(initialState: s)
	}()
	private let encoder: JSONEncoder
	private let decoder: JSONDecoder
	
	init(encoder: JSONEncoder, decoder: JSONDecoder) {
		self.encoder = encoder
		self.decoder = decoder
	}
}

// MARK: - NFTManager Extensions
// getNFT helpers
private extension NFTManager {
	func getNFT(
		_ request: HttpRequest,
		_ newToken: String?,
		isDebug: Bool = false
	) -> HttpResponse {
		let total = storage.withLock(\.nfts)
		
		var pipelineExecutor = RequestHandlerPipeline(request: request, total: total)
		pipelineExecutor.execute()
		
		guard let item = pipelineExecutor.foundedItem else {
			return .notFound(newToken)
		}
		
		return .json(item, newToken: newToken, encoder: encoder)
	}
}

// getFavoritesIDs helpers
private extension NFTManager {
	func getFavoritesIDs(
		_ request: HttpRequest,
		_ newToken: String?,
		isDebug: Bool = false
	) -> HttpResponse {
		let totalMask = storage.withLock(\.favourites).map(\.value)
		let total = storage.withLock(\.nfts).filter { totalMask.contains($0.id) }
		
		var pipelineExecutor = RequestHandlerPipeline(request: request, total: total)
		pipelineExecutor.execute()
		
		guard let items = pipelineExecutor.itemsList else {
			return .notFound(newToken)
		}
		
		return .json(items.map(\.id), newToken: newToken, encoder: encoder)
	}
}

// addFavoriteID helpers
private extension NFTManager {
	func addFavoriteID(
		_ request: HttpRequest,
		_ newToken: String?,
		isDebug: Bool = false
	) -> HttpResponse {
		let payload = request.buildRequestPayload()
		guard let id = payload.filterID else {
			return .unexpectedJSON(newToken)
		}
		
		storage.withLock { $0.addFavourite(id) }
		
		return .noContent(newToken)
	}
}

// removeFavoriteID helpers
private extension NFTManager {
	func removeFavoriteID(
		_ request: HttpRequest,
		_ newToken: String?,
		isDebug: Bool = false
	) -> HttpResponse {
		let payload = request.buildRequestPayload()
		guard let id = payload.filterID else {
			return .unexpectedJSON(newToken)
		}
		
		storage.withLock { $0.removeFavourite(id) }
		
		return .noContent(newToken)
	}
}

// getPurchasedIDs helpers
private extension NFTManager {
	func getPurchasedIDs(
		_ request: HttpRequest,
		_ newToken: String?,
		isDebug: Bool = false
	) -> HttpResponse {
		let total = storage.withLock(\.purchased)
		
		var pipelineExecutor = RequestHandlerPipeline(request: request, total: total)
		pipelineExecutor.execute()
		
		guard let items = pipelineExecutor.itemsList else {
			return .notFound(newToken)
		}
		
		return .json(
			items.map(\.value),
			newToken: newToken,
			encoder: encoder
		)
	}
}

// --- methods ---
extension NFTManager {
	func getNFTDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getNFT(request, newToken, isDebug: true)
	}
	func getNFTProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getNFT(request, newToken)
	}
	
	func getFavoritesIDsDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getFavoritesIDs(request, newToken, isDebug: true)
	}
	func getFavoritesIDsProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getFavoritesIDs(request, newToken)
	}
	
	func addFavoriteIDDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		addFavoriteID(request, newToken, isDebug: true)
	}
	func addFavoriteIDProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		addFavoriteID(request, newToken)
	}
	
	func removeFavoriteIDDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		removeFavoriteID(request, newToken, isDebug: true)
	}
	func removeFavoriteIDProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		removeFavoriteID(request, newToken)
	}
	
	func getPurchasedIDsDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getPurchasedIDs(request, newToken, isDebug: true)
	}
	func getPurchasedIDsProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getPurchasedIDs(request, newToken)
	}
}

// --- private methods ---
private extension NFTManager {
	func addPurchasedIDs(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let data = Data(request.body)
		guard let purchasedIDs = try? decoder.decode([String].self, from: data) else {
			return .unexpectedJSON(newToken)
		}
		
		storage.withLock { $0.addPurchases(purchasedIDs) }
		
		return .noContent(newToken)
	}
}

// --- SuccessPaymentNFTDelegate methods ---
extension NFTManager: SuccessPaymentNFTDelegate {
	func onSuccessPayment(order: OrderResponse) {
		storage.withLock { state in
			state.onSuccessPayment(order: order)
			state.addPurchases(order.nftsIDs)
		}
	}
}
