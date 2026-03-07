//
//  CurrenciesManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import os
import Foundation
import Swifter

final class CurrenciesManager {
	private let storage = OSAllocatedUnfairLock(initialState: CurrenciesStorage())
	private let encoder: JSONEncoder
	
	init(encoder: JSONEncoder) {
		self.encoder = encoder
	}
}

// MARK: - CurrenciesManager Extensions
// getCurrneciesIDs helpers
private extension CurrenciesManager {
	func getCurrenciesIDs(_ newToken: String?) -> HttpResponse {
		let total = storage.withLock(\.currenciesResponse)
		return .json(total, newToken: newToken, encoder: encoder)
	}
}

// getCurrencyByID helpers
private extension CurrenciesManager {
	func getCurrencyByID(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let total = storage.withLock(\.currencies)
		
		var pipelineExecutor = RequestHandlerPipeline(request: request, total: total)
		pipelineExecutor.execute()
		
		guard let item = pipelineExecutor.foundedItem else {
			return .notFound(newToken)
		}
		
		return .json(
			item,
			newToken: newToken,
			encoder: encoder
		)
	}
}

// --- methods ---
extension CurrenciesManager {
	func getCurrenciesIDsDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCurrenciesIDs(newToken)
	}
	
	func getCurrenciesIDsProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCurrenciesIDs(newToken)
	}
	
	func getCurrencyByIDDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCurrencyByID(request, newToken)
	}
	
	func getCurrencyByIDProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getCurrencyByID(request, newToken)
	}
}

// --- PaymentCurrencyDataSource methods ---
extension CurrenciesManager: PaymentCurrencyDataSource {
	func currency(for id: String) -> CurrencyResponse? {
		storage.withLock(\.currencies).lazy.first(where: { $0.id == id})
	}
}
