//
//  ImageCacherService.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 31.12.2025.
//

import UIKit
import Combine
import os

final class ImageLoadingWithCacheService: Sendable {
	static let shared = ImageLoadingWithCacheService()
	private let serviceState: OSAllocatedUnfairLock<ServiceState>
	private let loader: ImageLoader
	private let cache: LRUImageCache
	
	private init() {
		loader = ImageLoader()
		let nonisolatedMonitor: NetworkMonitorProtocol = NetworkMonitor.shared
		let isOnline = { nonisolatedMonitor.isOnline }
		let cancellables = Set<AnyCancellable>()
		
		serviceState = .init(
			initialState: ServiceState(
				cancellables: cancellables,
				isOnline: isOnline
			)
		)
		
		cache = .init(maxCount: Constants.imageCacheCountLimit)
		
		if Thread.isMainThread {
			MainActor.assumeIsolated {
				let scale = UIScreen.main.scale
				serviceState.withLock {
					$0.mainScale = scale
				}
			}
		}
		
		serviceState.withLock { state in
			NotificationCenter
				.default
				.publisher(for: UIApplication.didReceiveMemoryWarningNotification)
				.sink { [weak self] _ in
					self?.cache.removeOldest()
				}
				.store(in: &state.cancellables)
		}
	}
}

// MARK: - ImageLoadingWithCacheService Extensions
// --- helpers ---
private extension ImageLoadingWithCacheService {
	struct ServiceState: @unchecked Sendable {
		var cancellables: Set<AnyCancellable>
		var mainScale: CGFloat = 3
		let isOnline: () -> Bool
	}
}
// --- methods ---
extension ImageLoadingWithCacheService {
	func getFromCache(
		urlString: String
	) -> UIImage? {
		cache.image(forKey: urlString)
	}
	
	func loadImage(
		urlString: String,
		placeholder: UIImage,
		needsCache: Bool
	) async -> UIImage? {
		if needsCache, let cached = cache.image(forKey: urlString) {
			return cached == placeholder ? nil : cached
		}
		
		guard
			serviceState.withLock({ $0.isOnline() }),
			let host = URL(string: urlString)?.host(),
			!host.contains("ipfs") && !host.contains("cloudflare") // HARDCODE
		else { return nil }
	
		if let image = await loader.load(from: urlString) {
			let scale = await MainActor.run { UIScreen.main.scale }
			let targetSize = CGSize(width: 100 * scale, height: 100 * scale)
			
			let decodedThumbnail = await image.byPreparingThumbnail(ofSize: targetSize)
			
			let resultImage = decodedThumbnail ?? image
			
			if needsCache {
				cache.set(resultImage, forKey: urlString)
			}
			
			return resultImage
		}
		
		return nil
	}
}

//extension AnyCancellable {
//	func store<T: Sendable>(
//		in lock: OSAllocatedUnfairLock<T>,
//		access: @escaping @Sendable (inout T) -> Set<AnyCancellable>
//	){
//		lock.withLock { state in
//			var cancellables = access(&state)
//			self.store(in: &cancellables)
//		}
//	}
//}
