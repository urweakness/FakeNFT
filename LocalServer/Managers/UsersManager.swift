//
//  UsersManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import os
import Foundation
import Swifter

final class UsersManager {
	private let storage = OSAllocatedUnfairLock(initialState: UsersStorage())
	private let encoder: JSONEncoder
	
	init(encoder: JSONEncoder) {
		self.encoder = encoder
	}
}

// MARK: - UsersManager Extensions
// getUsersIDs helpers
private extension UsersManager {
	func getUsersIDs(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let total = storage.withLock(\.users)
		
		var pipelineExecutor = RequestHandlerPipeline(request: request, total: total)
		let payload = pipelineExecutor.execute()
		
		guard let items = pipelineExecutor.itemsList else {
			return .notFound(newToken)
		}
		
		return .json(
			UserListResponse(
				itemsIDs: items.map(\.id),
				page: payload.pagination?.page ?? 0,
				id: UUID().uuidString
			),
			newToken: newToken,
			encoder: encoder
		)
	}
}

// getUserByID helpers
private extension UsersManager {
	func getUserByID(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let payload = request.buildRequestPayload()
		guard let id = payload.filterID else { return .badRequest(nil) }
		
		guard let user = storage.withLock(\.users).first(where: { $0.id == id }) else {
			return .notFound(newToken)
		}
		return .json(
			user,
			newToken: newToken,
			encoder: encoder
		)
	}
}

// --- methods ---
extension UsersManager {
	func getUsersIDsDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getUsersIDs(request, newToken)
	}
	
	func getUsersIDsProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getUsersIDs(request, newToken)
	}
	
	func getUserByIDDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getUserByID(request, newToken)
	}
	
	func getUserByIDProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getUserByID(request, newToken)
	}
}
