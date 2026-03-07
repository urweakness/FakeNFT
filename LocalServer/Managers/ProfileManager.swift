//
//  ProfileManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import os
import Foundation
import Swifter

final class ProfileManager {
	private let storage = OSAllocatedUnfairLock(initialState: ProfileStorage())
	private let encoder: JSONEncoder
	private let decoder: JSONDecoder
	
	init(encoder: JSONEncoder, decoder: JSONDecoder) {
		self.encoder = encoder
		self.decoder = decoder
	}
}

// MARK: - ProfileManager Extensions
// getProfileDebug helpers
private extension ProfileManager {
	func getProfile(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		let profile = storage.withLock(\.profile)
		return .json(
			profile,
			newToken: newToken,
			encoder: encoder
		)
	}
}

// updateProfile helpers
private extension ProfileManager {
	func updateProfile(_ request: HttpRequest, _ newToken: String?, isDebug: Bool) -> HttpResponse {
		let data = Data(request.body)
		guard let response = try? decoder.decode(
			ProfileResponse.self,
			from: data
		) else { return .unexpectedJSON(newToken) }
		
		let updated = storage.withLock {
			$0.updateProfile(with: response, isDebug: isDebug)
		}
		
		return .json(
			updated,
			newToken: newToken,
			encoder: encoder
		)
	}
}

// --- methods ---
extension ProfileManager {
	func restoreFromBackup() {
		storage.withLock { $0.restoreFromBackup() }
	}
	
	func getProfileDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getProfile(request, newToken)
	}
	
	func getProfileProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		getProfile(request, newToken)
	}
	
	func updateProfileDebug(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		updateProfile(request, newToken, isDebug: true)
	}
	
	func updateProfileProd(_ request: HttpRequest, _ newToken: String?) -> HttpResponse {
		updateProfile(request, newToken, isDebug: false)
	}
}
