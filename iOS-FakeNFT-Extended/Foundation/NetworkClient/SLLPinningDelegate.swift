//
//  SLLPinningDelegate.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.01.2026.
//

import Foundation

final class SLLPinningDelegate: NSObject, URLSessionDelegate, Sendable {
	func urlSession(
		_ session: URLSession,
		didReceive challenge: URLAuthenticationChallenge,
		completionHandler: @escaping (
			URLSession.AuthChallengeDisposition,
			URLCredential?
		) -> Void
	) {
		#warning("TODO: CryptoKit for validation")
		completionHandler(.performDefaultHandling, nil)
	}
}
