//
//  PaymentOrderDataSource.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import os
import Foundation
import Swifter

protocol PaymentOrderDataSource: AnyObject {
	func getOrder() -> OrderResponse
}

protocol PaymentCurrencyDataSource: AnyObject {
	func currency(for id: String) -> CurrencyResponse?
}

protocol SuccessPaymentOrderDelegate: AnyObject {
	func onSuccessPayment(isDebug: Bool)
}

protocol SuccessPaymentNFTDelegate: AnyObject {
	func onSuccessPayment(order: OrderResponse)
}

final class PaymentManager {
	private let encoder: JSONEncoder
	private let decoder: JSONDecoder
	unowned var orderDataSource: PaymentOrderDataSource?
	unowned var currencyDataSource: PaymentCurrencyDataSource?
	unowned var orderDelegate: SuccessPaymentOrderDelegate?
	unowned var nftDelegate: SuccessPaymentNFTDelegate?
	
	init(encoder: JSONEncoder, decoder: JSONDecoder) {
		self.encoder = encoder
		self.decoder = decoder
	}
}

// MARK: - PaymentManager Extensions
// setPaymentCurrency helpers
private extension PaymentManager {
	func setPaymentCurrency(_ request: HttpRequest, _ newToken: String?, isDebug: Bool) -> HttpResponse {
		guard
			let currencyDataSource,
			let orderDataSource
		else { fatalError("Dependencies not set") }
		
		let payload = request.buildRequestPayload()
		guard let id = payload.filterID else { return .badRequest(nil) }

		guard
			let item = currencyDataSource.currency(for: id)
		else {
			return .unexpectedJSON(newToken)
		}
		
		let orderId = orderDataSource.getOrder().id

		return .json(
			CurrencySetResponse(
				orderId: orderId,
				currencyShortName: item.shortName,
				id: UUID().uuidString
			),
			newToken: newToken,
			encoder: encoder
		)
	}
}

// tokenzie helpers
private extension PaymentManager {
	func tokenize(_ request: HttpRequest, _ newToken: String?, isDebug: Bool) -> HttpResponse {
		let data = Data(request.body)
		
		guard let card = try? decoder.decode(
			CardDetails.self,
			from: data
		) else {
			return .unexpectedJSON(newToken)
		}
		
		let token = CardVault.shared.tokenize(card: card)
		return .json(
			TokenizationResponse(token: token),
			newToken: newToken,
			encoder: encoder
		)
	}
}

// performPayment helpers
private extension PaymentManager {
	func performPayment(_ request: HttpRequest, _ newToken: String?, isDebug: Bool) -> HttpResponse {
		guard
			let nftDelegate,
			let orderDelegate,
			let orderDataSource
		else { fatalError("Dependencies not set") }
		
		let data = Data(request.body)
		
		guard
			let payload = try? decoder.decode(
				PaymentConfirmPayload.self,
				from: data
			)
		else { return .unexpectedJSON(newToken) }
		
		guard let cardNumber = CardVault.shared.consume(token: payload.token) else {
			return .internalFailure(newToken, reason: "Payment token not found or expired")
		}
		
		if cardNumber.hasSuffix("1111") {
			return .internalFailure(newToken, reason: "Payment declined")
		} else {
			let order = orderDataSource.getOrder()
			nftDelegate.onSuccessPayment(order: order)
			orderDelegate.onSuccessPayment(isDebug: isDebug)
			
			return .json(
				PayResponse(
					transactionHash: UUID().uuidString,
					orderID: order.id,
					id: UUID().uuidString
				),
				newToken: newToken,
				encoder: encoder
			)
		}
	}
}

// --- methods ---
extension PaymentManager {
	func setPaymentCurrencyDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		setPaymentCurrency(request, newToken, isDebug: true)
	}
	
	func setPaymentCurrencyProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		setPaymentCurrency(request, newToken, isDebug: false)
	}
	
	func tokenizeDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		tokenize(request, newToken, isDebug: true)
	}
	
	func tokenizeProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		tokenize(request, newToken, isDebug: false)
	}
	
	func performPaymentDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		performPayment(request, newToken, isDebug: true)
	}
	
	func performPaymentProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		performPayment(request, newToken, isDebug: false)
	}
}
