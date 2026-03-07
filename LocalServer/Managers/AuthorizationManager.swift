//
//  AuthorizationManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import Foundation
import Swifter

final class AuthorizationManager {
	private(set) var otpSendScriptPath = ""
	private let encoder: JSONEncoder
	private let decoder: JSONDecoder
	private let usersStore: ServerUserStore
	private let jwt: ServerJWTManager
	
	init(
		encoder: JSONEncoder,
		decoder: JSONDecoder,
		jwt: ServerJWTManager = .init()
	) {
		self.encoder = encoder
		self.decoder = decoder
		self.usersStore = .init(decoder: decoder, encoder: encoder)
		self.jwt = jwt
	}
}

// MARK: - AuthorizationManager Extenisons
// --- methods ---
extension AuthorizationManager {
	func setOTPSendScriptPath(_ path: String) {
		otpSendScriptPath = path
	}
	
	func getUsersStore() -> ServerUserStore {
		usersStore
	}
	
	func getJWTManager() -> ServerJWTManager {
		jwt
	}
	
	func restoreUsers() {
		usersStore.restoreFromBackup()
	}
}

// auth helpers
private extension AuthorizationManager {
	func trySendOTP(payload: AuthorizationPayload, code: String) -> Bool {
		if let _ = try? LocalOTPSender
			.sendOTPViaAppleScript(
				scriptPath: otpSendScriptPath,
				phoneNumber: payload.phoneNumber,
				code: code
			) {
			return true
		} else {
			print("Could't send OTP")
			return false
		}
	}
	
	func getAuthPayload(body: [UInt8]) -> AuthorizationPayload? {
		let data = Data(body)
		if let authPayload = try? decoder.decode(
			AuthorizationPayload.self,
			from: data
		) {
			return authPayload
		} else {
			print("BAD JSON")
			return nil
		}
	}
	
	func generateOTP() -> String {
		let length = 6
		return (0..<length).map { _ in ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"].randomElement()! }.joined()
	}
	
	func generateRequestID() -> String {
		let reqID = UUID().uuidString
		return reqID
	}
	
	func saveUser(
		payload: AuthorizationPayload,
		reqID: String,
		code: String,
		isDebug: Bool
	) {
		let user = ServerUser(
			id: .init(),
			phoneNum: payload.phoneNumber,
			requestID: reqID,
			generatedOTP: code
		)
		
		usersStore.add(user, isDebug: isDebug)
	}
	
	func authorize(_ body: [UInt8], isDebug: Bool = false) -> HttpResponse {
		guard let payload = getAuthPayload(body: body) else {
			return .unexpectedJSON()
		}
		
		let code = generateOTP()
		let reqID = generateRequestID()
		
		guard trySendOTP(payload: payload, code: code) else {
			return .internalFailure(reason: "Could't send OTP")
		}
		
		saveUser(payload: payload, reqID: reqID, code: code, isDebug: isDebug)
		
		return .json(
			AuthorizationResponse(
				phoneNumber: payload.phoneNumber,
				requestID: reqID
			),
			encoder: encoder
		)
	}
}

// otp helpers
private extension AuthorizationManager {
	func getOTPPayload(body: [UInt8]) -> OTPAuthorizationPaylaod? {
		let data = Data(body)
		
		if let otpPayload = try? decoder.decode(
			OTPAuthorizationPaylaod.self,
			from: data
		) {
			return otpPayload
		} else {
			return nil
		}
	}
	
	func validateOTP(user: ServerUser, payload: OTPAuthorizationPaylaod) -> Bool {
		if
			user.requestID == payload.requestID,
			user.generatedOTP == payload.otp
		{
			true
		} else {
			false
		}
	}
	
	func findUser(by phoneNumber: String) -> ServerUser? {
		usersStore.findUserByPhoneNum(phoneNumber)
	}
	
	func updateUser(
		userID: UUID,
		phoneNumber: String,
		jwt: JWTState,
		isDebug: Bool
	) {
		let userUpdates = ServerUser(
			id: userID,
			phoneNum: phoneNumber,
			jwt: jwt,
			requestID: nil,
			securityVersion: 1,
			lastLoginAt: .now
		)
		
		usersStore.update(userUpdates, isDebug: isDebug)
	}
	
	func submitOTP(_ body: [UInt8], isDebug: Bool = false) -> HttpResponse {
		guard let payload = getOTPPayload(body: body) else {
			return .unexpectedJSON()
		}
		
		let phNumber = "8\(payload.phoneNumber)"
		
		guard let user = findUser(by: phNumber) else {
			return .badRequest(.json(["error": "user not found"]))
		}
		
		guard validateOTP(user: user, payload: payload) else {
			return .badRequest(.json(["error": "expired otp"]))
		}
		
		guard let processedJWT = try? jwt.generate(by: user.id.uuidString) else {
			return .internalServerError
		}
		
		updateUser(
			userID: user.id,
			phoneNumber: phNumber,
			jwt: processedJWT,
			isDebug: isDebug
		)
		
		return .json(
			OTPAuthorizationResponse(
				phoneNumber: phNumber,
				accessToken: processedJWT.accessToken,
				refreshToken: processedJWT.refreshToken
			),
			encoder: encoder
		)
	}
}

// logout helpers
private extension AuthorizationManager {	
	func logout(headers: [String:String], isDebug: Bool = false) -> HttpResponse {
		guard
			let token = jwt.rawAccessToken(from: headers),
			let user = usersStore.findUserByAccessToken(token)
		else {
			return .internalServerError
		}
		
		let updatedUser = ServerUser(
			id: user.id,
			phoneNum: user.phoneNum,
			securityVersion: user.securityVersion,
			lastLoginAt: .now
		)
		
		usersStore.update(updatedUser, isDebug: isDebug)
		
		return .noContent()
	}
}

// --- methods ---
extension AuthorizationManager {
	func authorizeDebug(_ request: HttpRequest, _: String?) -> HttpResponse {
		authorize(request.body, isDebug: true)
	}
	
	func authorizeProd(_ request: HttpRequest, _: String?) -> HttpResponse {
		authorize(request.body)
	}
	
	func submitOTPDebug(_ request: HttpRequest, _: String?) -> HttpResponse {
		submitOTP(request.body, isDebug: true)
	}
	
	func submitOTPProd(_ request: HttpRequest, _: String?) -> HttpResponse {
		submitOTP(request.body)
	}
	
	func logoutDebug(_ request: HttpRequest, _: String?) -> HttpResponse {
		logout(headers: request.headers, isDebug: true)
	}
	
	func logoutProd(_ request: HttpRequest, _: String?) -> HttpResponse {
		logout(headers: request.headers)
	}
}
