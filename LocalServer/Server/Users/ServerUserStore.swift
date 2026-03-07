//
//  ServerUserStore.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Foundation
import os

extension OSAllocatedUnfairLock {
	func setState(_ state: State) {
		withLock { $0 = state }
	}
}

fileprivate let usersKey: String = "ServerUserStore.users.Key"
fileprivate let phonesKey: String = "ServerUserStore.phoneToID.Key"
fileprivate let tokensKey: String = "ServerUserStore.accessTokenToID.Key"

final class ServerUserStore: @unchecked Sendable {
	private let accessTokenToID = OSAllocatedUnfairLock(initialState: [String: String]())
	private let phoneToID = OSAllocatedUnfairLock(initialState: [String: String]())
	private let users = OSAllocatedUnfairLock(initialState: [String: ServerUser]())
	
	private let lock = NSLock()
	private let decoder: JSONDecoder
	private let encoder: JSONEncoder
	
	private let storage = UserDefaults.standard
	
	private var backupTask: Task<Void, Never>?
	
	init(decoder: JSONDecoder, encoder: JSONEncoder) {
		self.decoder = decoder
		self.encoder = encoder
	}
	
	deinit {
		backupTask?.cancel()
	}
}

// MARK: - ServerUserStore Extensions
// --- methods ---
extension ServerUserStore {
	func restoreFromBackup() {
		lock.lock()
		restoreUsers()
		restorePhones()
		restoreTokens()
		lock.unlock()
	}
	
	func findUserByPhoneNum(_ phoneNum: String) -> ServerUser? {
		users.withLock { state in
			if let id = phoneToID.withLock({ $0[phoneNum] }) {
				return state[id]
			} else {
				return nil
			}
		}
	}
	
	func findUserByAccessToken(_ token: String) -> ServerUser? {
		users.withLock { state in
			if let id = accessTokenToID.withLock({ $0[token] }) {
				return state[id]
			} else {
				return nil
			}
		}
	}
	
	func add(_ user: ServerUser, isDebug: Bool) {
		users.withLock { state in
			state[user.id.uuidString] = user
			phoneToID.withLock {
				$0[user.phoneNum] = user.id.uuidString
			}
			if let accessToken = user.jwt?.accessToken {
				accessTokenToID.withLock { $0[accessToken] = user.id.uuidString }
			}
			
			if !isDebug {
				debounceBackup()
			}
		}
	}
	
	func remove(user: ServerUser, isDebug: Bool) {
		users.withLock {
			let _ = $0.removeValue(forKey: user.id.uuidString)
			phoneToID.withLock {
				let _ = $0.removeValue(forKey: user.phoneNum)
			}
			if let accessToken = user.jwt?.accessToken {
				accessTokenToID.withLock {
					let _ = $0.removeValue(forKey: accessToken)
				}
			}
			
			if !isDebug {
				debounceBackup()
			}
		}
	}
	
	func update(_ user: ServerUser, isDebug: Bool) {
		users.withLock {
			$0[user.id.uuidString] = user
			
			phoneToID.withLock {
				$0[user.phoneNum] = user.id.uuidString
			}
			if let accessToken = user.jwt?.accessToken {
				accessTokenToID.withLock {
					$0[accessToken] = user.id.uuidString
				}
			}
			
			if !isDebug {
				debounceBackup()
			}
		}
	}
}

// --- private methods ---
private extension ServerUserStore {
	func debounceBackup() {
		backupTask?.cancel()
		backupTask = Task {
			try? await Task
				.sleep(
					for: .seconds(1),
					tolerance: .seconds(0.5),
					clock: .suspending
				)
			makeBackup()
		}
	}
	
	func makeBackup() {
		lock.lock()
		users.withLock { storage.set($0, forKey: usersKey) }
		phoneToID.withLock { storage.set($0, forKey: phonesKey) }
		accessTokenToID.withLock { storage.set($0, forKey: tokensKey) }
		lock.unlock()
	}
	
	func restoreUsers() {
		if let found = storage.dictionary(forKey: usersKey) as? [String: ServerUser] {
			users.setState(found)
		} else {
			print("couldn't find any users in backup")
		}
	}
	
	func restorePhones() {
		if let found = storage.dictionary(forKey: phonesKey) as? [String: String] {
			phoneToID.setState(found)
		} else {
			print("couldn't find any phoneToID in backup")
		}
	}
	
	func restoreTokens() {
		if let found = storage.dictionary(forKey: tokensKey) as? [String: String] {
			accessTokenToID.setState(found)
		} else {
			print("couldn't find any accessTokenToID in backup")
		}
	}
}
