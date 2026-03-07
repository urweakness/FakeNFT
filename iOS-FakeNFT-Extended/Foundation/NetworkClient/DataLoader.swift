//
//  DataLoader.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 03.12.2025.
//

import Observation
import Foundation

#warning("TODO: Remove or refactor")

//@MainActor
//@Observable
//final class DataLoader {	
//	func fetchData<T: Decodable>(
//		function: String = #function,
//		_ operation: @escaping @Sendable () async throws -> T
//	) async throws -> T {
//		guard monitor.isOnline else {
//			throw NSError(domain: "No internet connection", code: 1)
//		}
//		
//		loadingState = .loading
//		
//		do {
//			defer {
//				resetState()
//			}
//			return try await operation()
//		} catch let error where error is CancellationError ||
//			error.localizedDescription.lowercased().contains("cancelled") ||
//			error.localizedDescription.lowercased().contains("отменено")
//		{
//			print("\(function) was cancelled")
//			loadingState = .idle
//			throw CancellationError()
//		} catch {
//			print("[DataLoader] fetch error: \(error.localizedDescription)")
//			throw error
//		}
//	}
//	
//	func resetState() {
//		loadingState = .idle
//	}
//	
//	func setLoadingStateFromWebsite(_ state: LoadingState) {
//		self.loadingState = state
//	}
//}
