//
//  ProfileStorage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 23.02.2026.
//

import Foundation

fileprivate let profileKey = "ProfileStorage.profile.Key"

final class ProfileStorage: @unchecked Sendable {
	private(set) var profile = _profileMock
	private let storage = UserDefaults.standard
	
	private var backupTask: Task<Void, Never>?
	
	deinit {
		backupTask?.cancel()
	}
}

extension ProfileStorage {
	func updateProfile(with payload: ProfileResponse, isDebug: Bool) -> ProfileResponse {
		profile = .init(
			name: payload.name,
			avatarURLString: payload.avatarURLString,
			description: payload.description,
			websiteURLString: payload.websiteURLString,
			id: profile.id
		)
		
		if !isDebug {
			scheduleBackup()
		}
		
		return profile
	}
	
	func restoreFromBackup() {
		if let profile = storage.object(forKey: profileKey) as? ProfileResponse {
			self.profile = profile
		} else {
			print("couldn't restore profile")
		}
	}
}

private extension ProfileStorage {
	func scheduleBackup() {
		backupTask?.cancel()
		backupTask = Task {
			try? await Task.sleep(
				for: .seconds(1),
				tolerance: .seconds(0.5),
				clock: .suspending
			)
			
			makeBackup()
		}
	}
	
	func makeBackup() {
		storage.set(profile, forKey: profileKey)
	}
}

fileprivate var _profileMock: ProfileResponse {
	.init(
		name: "Bla bla name",
		avatarURLString: "https://i.pravatar.cc/150?img=1",
		description: "NFT collector",
		websiteURLString: "https://google.com",
		id: UUID().uuidString
	)
}
