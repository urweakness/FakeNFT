//
//  AuthorizationView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.01.2026.
//

import SwiftUI

fileprivate let appIconSize: CGFloat = 150

struct AuthorizationView: View {
	@State private var viewModel: AuthorizationViewModel
	
	@Namespace private var authTransition
	@FocusState private var focusedField: AuthField?
	@State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
	
	init(
		service: AuthDIContainerProtocol,
		secureStorage: AuthSecureStorage,
		onBack: @escaping () -> Void,
		onComplete: @escaping () -> Void
	) {
		_viewModel = .init(
			initialValue: .init(
				service: service,
				secureStorage: secureStorage,
				onBack: onBack,
				onComplete: onComplete
			)
		)
	}
	
	var body: some View {
		ZStack {
			Color.ypWhite.ignoresSafeArea()
			content
		}
//		.applyRepeatableAlert(
//			isPresented: $viewModel.errorIsPresented,
//			message: .loginError,
//			didTapRepeat: viewModel.
//		)
//		.animation(
//			.default,
//			value: viewModel.errorIsPresented
//		)
		.onReceive(timer, perform: viewModel.onTimerTick)
		.task(viewModel.restorePhoneNumberFromStorage)
	}
	
	private var content: some View {
		VStack(spacing: 100) {
			Color.clear.frame(height: 0)
			
			AuthorizationTextContentView(
				title: viewModel.flowTitle,
				description: viewModel.flowDescription
			)
			
			Group {
				if viewModel.isOTP {
					OTPView()
						.onChange(of: viewModel.otp, checkOTP)
						.task {
							focusedField = .otp
							viewModel.performFirstAppearOTPSender()
						}
				} else {
					PhoneVerificationView(
						value: $viewModel.phoneNumber,
						namespace: authTransition,
						focusedField: _focusedField
					)
					.task { focusedField = .phone }
				}
			}
			.frame(height: 80)
			Spacer()
		}
		.safeAreaInset(edge: .top) {
			AuthorizationTopToolbarView(
				backAction: viewModel.backAction,
				proceedAction: viewModel.performOTP,
				isOTP: viewModel.isOTP,
				isLoading: viewModel.isLoading,
				phoneNumberCount: viewModel.phoneNumber.count
			)
		}
		.animation(Constants.defaultAnimation, value: viewModel.isOTP)
		.onChange(of: viewModel.isLoading, onChangeIsLoadingState)
		.onChange(of: focusedField, onFocusFieldChange)
		.ignoresSafeArea(.keyboard)
		.allowsHitTesting(!viewModel.isLoading)
	}
}

// MARK: - AuthorizationView Extensions
// --- subviews ---
private extension AuthorizationView {
	func OTPView() -> some View {
		VStack(spacing: 16) {
			OTPVerificationView(
				value: $viewModel.otp,
				namespace: authTransition,
				typingState: viewModel.typingState,
				clearField: { viewModel.otp = "" },
				focusedField: _focusedField
			)
			.animation(Constants.defaultAnimation, value: viewModel.typingState)
			
			OTPVerificationResendButtonView(
				isLoading: viewModel.isLoading,
				performOTPSender: viewModel.performOTPSender,
				estimatedOTPResendTime: viewModel.estimatedOTPResendTime
			)
			.animation(Constants.defaultAnimation, value: viewModel.isLoading)
		}
	}
}

// --- helpers ---
private extension AuthorizationView {
	func onChangeIsLoadingState(_: Bool, isLoading: Bool) {
		if isLoading {
			focusedField = nil
			return
		}
		
		focusedField = viewModel.isOTP ? .otp : .phone
	}
	
	func onFocusFieldChange(_: AuthField?, state: AuthField?) {
		viewModel.typingState = state == .otp ? .typing : .none
	}
	
	func checkOTP(_: String, newValue otp: String) {
		if otp.count == 6 {
			viewModel.performOTPVerify()
		}
	}
}

// MARK: - Preview
#if DEBUG
#Preview {
	NavigationStack {
		AuthorizationView(
			service: AppContainer.debugMock.makeAuthDIContainer(),
			secureStorage: .init(service: Constants.userDataKeychainService),
			onBack: {},
			onComplete: {}
		)
	}
}
#endif
