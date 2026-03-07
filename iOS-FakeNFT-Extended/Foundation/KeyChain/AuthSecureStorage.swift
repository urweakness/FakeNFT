//
//  KeyChain.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.01.2026.
//

import Foundation
import Security

enum KeychainError: Error {
	case unhandled(OSStatus)
	case itemNotFound
	case invalidQuery
	
	var localizedDescription: String {
		switch self {
		case .unhandled(let status):
			return "Keychain error: \(status)"
		case .itemNotFound:
			return "Аккаунт не найден"
		case .invalidQuery:
			return "Неверный запрос"
		}
	}
}

actor AuthSecureStorage {
	private let service: String
	private let accessTokenKey = "com.auth.accessToken"
	private let refreshTokenKey = "com.auth.refreshToken"
	private let phoneNumberKey = "com.auth.phoneNumber"
	
	init(service: String) {
		self.service = service
	}
}

// MARK: - AuthSecureStorage Extensions
// --- internal ---
extension AuthSecureStorage {
	var accessToken: String? {
		try? readToken(accessTokenKey)
	}
	
	var refreshToken: String? {
		try? readToken(refreshTokenKey)
	}
	
	var phoneNumber: String? {
		try? readToken(phoneNumberKey)
	}
	
	func setPhoneNumber(_ phoneNumber: String) throws {
		try save(phoneNumber, for: phoneNumberKey)
	}
	
	func setTokens(accessToken: String, refreshToken: String) throws {
		try save(accessToken, for: accessTokenKey)
		try save(refreshToken, for: refreshTokenKey)
	}
	
	func updateAccessToken(_ token: String) throws {
		try save(token, for: accessTokenKey)
	}
	
	func logout() throws {
		let query = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrService as String: service
		].asCFDict
		
		let status = SecItemDelete(query)
		guard status == errSecSuccess || status == errSecItemNotFound else {
			throw KeychainError.unhandled(status)
		}
	}
}

// --- private ---
private extension AuthSecureStorage {
	func save(_ token: String, for key: String) throws {
		let baseQuery = makeBaseQuery(forKey: key)
		let attributes = try makeSaveAttributes(token: token)
		
		let addQuery = baseQuery.merging(attributes) { $1 }.asCFDict
		let status = SecItemAdd(addQuery, nil)
		
		if status == errSecDuplicateItem {
			let updateStatus = SecItemUpdate(
				baseQuery.asCFDict,
				attributes.asCFDict
			)
			if updateStatus != errSecSuccess {
				throw KeychainError.unhandled(updateStatus)
			}
		} else if status != errSecSuccess {
			throw KeychainError.unhandled(status)
		}
	}

	func readToken(_ key: String) throws -> String {
		var query = makeBaseQuery(forKey: key)
		query[kSecReturnData as String] = true
		query[kSecMatchLimit as String] = kSecMatchLimitOne
		
		var item: CFTypeRef?
		let status = SecItemCopyMatching(query.asCFDict, &item)
		
		guard status == errSecSuccess,
			  let data = item as? Data,
			  let token = String(data: data, encoding: .utf8) else {
			throw KeychainError.itemNotFound
		}
		return token
	}
}

// --- builder ---
private extension AuthSecureStorage {
	var baseQuery: [String: Any] {
		[
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrService as String: service
		]
	}
	func makeBaseQuery(forKey key: String) -> [String: Any] {
		[
			kSecAttrAccount as String: key
		].merging(baseQuery) { $1 }
	}
	
	func makeSaveAttributes(token: String) throws -> [String: Any] {
		guard let data = token.data(using: .utf8) else { throw KeychainError.invalidQuery }
		return [
			kSecValueData as String: data,
			kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
		]
	}
}

// MARK: - Dictionary helper
private extension Dictionary where Key == String, Value == Any {
	var asCFDict: CFDictionary {
		self as CFDictionary
	}
}
