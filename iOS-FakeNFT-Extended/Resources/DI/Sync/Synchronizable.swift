//
//  Synchronizable.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 20.01.2026.
//


protocol Synchronizable: Sendable {
	func synchronize() async throws
}