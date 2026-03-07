//
//  CollectionsManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import os
import Foundation
import Swifter

final class CollectionsManager {
	private let storage = OSAllocatedUnfairLock(initialState: CollectionsStorage())
	private let encoder: JSONEncoder
	
	init(encoder: JSONEncoder) {
		self.encoder = encoder
	}
}

// MARK: - CollectionsManager Extensions
// colletionsIDs helpers
private extension CollectionsManager {
	func getCollectionsIDs(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let total = storage.withLock(\.collections)
		
		var pipelineExecutor = RequestHandlerPipeline(
			request: request,
			total: total
		)
		let payload = pipelineExecutor.execute()
		
		guard let items = pipelineExecutor.itemsList else {
			return .notFound(newToken)
		}
		
		return .json(
			CatalogCollectionResponse(
				itemsIDs: items.map(\.id),
				id: UUID().uuidString,
				page: payload.pagination?.page ?? 0
			),
			newToken: newToken,
			encoder: encoder
		)
	}
}

// getCollection helpers
private extension CollectionsManager {
	func getCollection(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let total = storage.withLock(\.collections)
		
		var pipelineExecutor = RequestHandlerPipeline(request: request, total: total)
		pipelineExecutor.execute()
		
		guard let item = pipelineExecutor.foundedItem else {
			return .notFound(newToken)
		}
		
		return .json(item, newToken: newToken, encoder: encoder)
	}
}

// --- methods ---
extension CollectionsManager {
	func getCollectionsIDsDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCollectionsIDs(request, newToken)
	}
	
	func getCollectionsIDsProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCollectionsIDs(request, newToken)
	}
	
	func getCollectionDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCollection(request, newToken)
	}
	
	func getCollectionProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCollection(request, newToken)
	}
}
