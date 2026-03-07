//
//  AuthorizationViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.01.2026.
//

import SwiftUI

@MainActor
@Observable
final class AuthorizationViewModel {
	private let service: AuthDIContainerProtocol
	private let secureStorage: AuthSecureStorage
	private let onBack: () -> Void
	private let onComplete: () -> Void
	
	private var didFirstAppearOTPSent = false
	
	private(set) var isOTP = false {
		didSet {
			if isOTP {
				flowTitle = ("+7 ___ ___ __ __").formatPhoneNumber(with: phoneNumber)
				flowDescription = "We have sent you an SMS with the code"
			} else {
				flowTitle = "Your phone"
				flowDescription = "Please confirm your country code and enter your phone number."
			}
		}
	}
	private(set) var isLoading = false
	private(set) var otpTimoutItem = OTPTimout.initial {
		didSet {
			estimatedOTPResendTime = otpTimoutItem.interval
		}
	}
	private(set) var estimatedOTPResendTime: Int?
	private(set) var flowTitle = "Your phone"
	private(set) var flowDescription = "Please confirm your country code and enter your phone number."
	
	var typingState: TypingState = .none
	var phoneNumber = ""
	var otp = ""
	var errorIsPresented = false
	
	@ObservationIgnored private var requestId: String?
	
	init(
		service: AuthDIContainerProtocol,
		secureStorage: AuthSecureStorage,
		onBack: @escaping () -> Void,
		onComplete: @escaping () -> Void
	) {
		self.service = service
		self.secureStorage = secureStorage
		self.onBack = onBack
		self.onComplete = onComplete
	}
}

// MARK: - AuthorizationViewModel Extensions
// --- private helpers ---
private extension AuthorizationViewModel {
	func onSuccededAction() {
		HapticPerfromer.shared.play(.notification(.success))
		onComplete()
	}
	
	func onError(_ description: String) {
		print(description)
		HapticPerfromer.shared.play(.notification(.error))
		errorIsPresented = true
	}
}

// --- actions handlers ---
private extension AuthorizationViewModel {
	func sendOTP() async {
		do {
			let response = try await service.provider.authorize(with: "8" + phoneNumber)
			requestId = response.requestID
			
			otp = ""
			isOTP = true
		} catch {
			onError(
				"couldn't proceed AUTH for phoneNumber: \(phoneNumber) | error: \(error.localizedDescription) | \(error)"
			)
		}
	}
	
	func verifyOTP() async {
		#warning("TODO: handle no requestId error")
		guard let requestId else { return }
		
		do {
			let response = try await service.provider.confirmOTP(
				otp,
				with: phoneNumber,
				using: requestId
			)

			typingState = .valid
			onSuccededAction()
			try? await Task.sleep(for: .seconds(0.25))
		} catch {
			otp = ""
			typingState = .invalid
			try? await Task.sleep(for: .seconds(0.25))
//			onError(
//				"couldn't proceed OTP for phoneNumber: \(phoneNumber) | error: \(error.localizedDescription)"
//			)
		}
	}
}

// --- navigation ---
extension AuthorizationViewModel {
	func performOTPSender() {
		HapticPerfromer.shared.play(.impact(.light))
		
//		guard !isLoading else { return }
//		isLoading = true
		requestId = nil
		
		otpTimoutItem = otpTimoutItem.next
		
		Task(priority: .userInitiated) {
			defer { isLoading = false }
			await sendOTP()
		}
	}
	
	func performFirstAppearOTPSender() {
		guard !didFirstAppearOTPSent else { return }
		didFirstAppearOTPSent = true
		performOTPSender()
	}
	
	func performOTPVerify() {
		HapticPerfromer.shared.play(.impact(.light))
		
		guard !isLoading else { return }
		isLoading = true
		
		Task(priority: .userInitiated) {
			defer { isLoading = false }
			await verifyOTP()
		}
	}
	
	func performOTP() {
		isOTP = true
	}
	
	func backAction() {
		if !isOTP {
			UIApplication.shared.sendAction(
				#selector(UIResponder.resignFirstResponder),
				to: nil, from: nil, for: nil
			)
			onBack()
			return
		}
		
		isOTP = false
		otp = ""
	}
	
	func restorePhoneNumberFromStorage() async {
		phoneNumber = await secureStorage.phoneNumber ?? ""
	}
	
	func onTimerTick(_: Date) {
		guard estimatedOTPResendTime != nil else { return }
		if estimatedOTPResendTime == 0 {
			estimatedOTPResendTime = nil
			return
		}
		estimatedOTPResendTime? -= 1
	}
}

enum OTPTimout: UInt8 {
	case initial, first, second, third, other
	var interval: Int {
		switch self {
		case .initial: return 0
		case .first: return 15
		case .second: return 60
		case .third: return 60 * 3
		case .other: return 60 * 5
		}
	}
	
	var next: Self {
		let index = self.rawValue + 1
		if let item = Self(rawValue: index) {
			return item
		} else {
			return self
		}
	}
}
