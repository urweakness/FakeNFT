//
//  PaymentMethodChooseViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 24.12.2025.
//

import SwiftUI

@Observable
@MainActor
final class PaymentMethodChooseViewModel {
	private let service: PaymentDIContainerProtocol
	private let onComplete: () -> Void
	
	private(set) var currencies = [CurrencyResponse]()
	private(set) var selectedCurrency: CurrencyResponse?
	private(set) var paymentInProgress = false
	var alertIsPresented = false
	
	init(
		service: PaymentDIContainerProtocol,
		onComplete: @escaping () -> Void,
	) {
		self.service = service
		self.onComplete = onComplete
	}
}

// MARK: - PaymentMethodChooseViewModel Extensions
// --- internal helpers ---
extension PaymentMethodChooseViewModel {
	private func onError(_ error: Error) {
		paymentInProgress = false
		
		guard !(error is CancellationError) else { return }
		HapticPerfromer.shared.play(.notification(.error))
		
		withAnimation(Constants.defaultAnimation) {
			alertIsPresented = true
		}
	}
	
	func loadPaymentMethods() async {
		do {
			let newCurrencies = try await service.getCurrencies()
			
			guard newCurrencies != currencies else { return }
			HapticPerfromer.shared.play(.impact(.light))
			
			currencies = newCurrencies
		} catch {
			onError(error)
		}
	}
	
	func didUpdateCurrencies(_ notification: Notification) {
		guard
			let newCurrencies = notification.userInfo?[BackgroundUpdateKey.currencies(.adding)] as? [CurrencyResponse],
			let idsToRemove = notification.userInfo?[BackgroundUpdateKey.currencies(.removal)] as? [String]
		else { return }
		
		currencies.removeAll(where: { idsToRemove.contains($0.id) })
		currencies.append(contentsOf: newCurrencies)
		
		self.currencies = currencies
	}
	
	func didTapBuyButton() {
//		Task(priority: .userInitiated) {
//			do {
//				HapticPerfromer.shared.play(.impact(.medium))
//				
//				paymentInProgress = true
//				guard let selectedCurrency else {
//					throw NSError(domain: "Currency is nil", code: 0, userInfo: nil)
//				}
//
//				try await cartService.pay(usingCurrencyID: selectedCurrency.id)
//				
//				HapticPerfromer.shared.play(.notification(.success))
//				
//				onComplete()
//			} catch {
//				onError(error)
//			}
//		}
	}
	
	func setCurrency(_ currency: CurrencyResponse?) {
		withAnimation(.easeInOut(duration: 0.25)) {
			selectedCurrency = currency
		}
	}
}
