//
//  OrderManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import os
import Foundation
import Swifter

final class OrderManager {
	private let storage: OSAllocatedUnfairLock<OrderStorage> = {
		let s = OrderStorage()
		s.restoreFromBackup()
		return OSAllocatedUnfairLock(initialState: s)
	}()
	private let encoder: JSONEncoder
	
	init(encoder: JSONEncoder) {
		self.encoder = encoder
	}
}

// MARK: - OrderManager Extensions
// getOrder helpers
private extension OrderManager {
	func getOrder(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let order = storage.withLock(\.order)
		return .json(
			order,
			newToken: newToken,
			encoder: encoder
		)
	}
}

// removeOrderNFTID helpers
private extension OrderManager {
	func removeOrderNFTID(_ request: HttpRequest, _ newToken: String?, isDebug: Bool) -> HttpResponse {
		let payload = request.buildRequestPayload()
		guard let id = payload.filterID else {
			return .unexpectedJSON(newToken)
		}
		
		storage.withLock { $0.updateOrder(removing: [id], isDebug: isDebug) }
		
		return .noContent(newToken)
	}
}

// addOrderNFTID helpers
private extension OrderManager {
	func addOrderNFTID(_ request: HttpRequest, _ newToken: String?, isDebug: Bool) -> HttpResponse {
		let payload = request.buildRequestPayload()
		guard let id = payload.filterID else {
			return .unexpectedJSON(newToken)
		}
		
		storage.withLock { $0.updateOrder(applying: [id], isDebug: isDebug) }
		
		return .noContent(newToken)
	}
}

// --- methods ---
extension OrderManager {
	func getOrderDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getOrder(request, newToken)
	}
	
	func getOrderProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getOrder(request, newToken)
	}
	
	func addOrderNFTIDDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		addOrderNFTID(request, newToken, isDebug: true)
	}
	
	func addOrderNFTIDProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		addOrderNFTID(request, newToken, isDebug: false)
	}
	
	func removeOrderNFTIDDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		removeOrderNFTID(request, newToken, isDebug: true)
	}
	
	func removeOrderNFTIDProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		removeOrderNFTID(request, newToken, isDebug: false)
	}
}

// --- PaymentOrderDataSource methods ---
extension OrderManager: PaymentOrderDataSource {
	func getOrder() -> OrderResponse {
		storage.withLock(\.order)
	}
}

// --- SuccessPaymentOrderDelegate methods ---
extension OrderManager: SuccessPaymentOrderDelegate {
	func onSuccessPayment(isDebug: Bool) {
		storage.withLock { $0.onSuccessPayment(isDebug: isDebug) }
	}
}
