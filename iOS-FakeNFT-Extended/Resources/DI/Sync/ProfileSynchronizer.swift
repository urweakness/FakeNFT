//
//  ProfileSynchronizer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 20.01.2026.
//


protocol ProfileSynchronizerProtocol: Sendable, Synchronizable {
	var remoteProvider: ProfileRequestableProvider { get }
	var localProvider: ProfileDBProvider { get }
}

struct ProfileSynchronizer: ProfileSynchronizerProtocol {
	let remoteProvider: ProfileRequestableProvider
	let localProvider: ProfileDBProvider
	
	func synchronize() async throws {
		let remote = try await remoteProvider.getProfile()
		let local = try await localProvider.getProfile()
		
		guard remote != local else { return }
		try await localProvider.syncProfile(remote)
	}
}
