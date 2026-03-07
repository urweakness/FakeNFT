//
//  BackgroundUpdater.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 05.01.2026.
//

import Observation
import Foundation
import os

enum BackgroundUpdateKey: Hashable {
	case cart(Key)
	case currencies(Key)
	case profile
	case favorites(Key)
	case owned(Key)
	
	enum Key {
		case removal, adding
	}
}

#warning("TODO: refactor polling states")

struct PollingState: Sendable {
	var tab: Tab = .catalog
	var path = [Page]()
	var isUpdating = false
	
	var currentConfig: Config {
		guard let lastPage = path.last else {
			return .stopped
		}
		
		#warning("TODO: add missing cases")
		switch tab {
		case .cart:
			if case .main = lastPage {
				return Config(
					interval: .aggressive,
					targets: [.cart]
				)
			}
			
			if case .cart(let page) = lastPage {
				switch page {
				case .paymentMethodChoose:
					return Config(
						interval: .normal,
						targets: [.currencies]
					)
					
				case .successPayment:
					return .stopped
					
				@unknown default:
					return .standard
				}
			}
			
		case .catalog:
			if case .main = lastPage {
				return .stopped
			}
			
			if case .catalog(let page) = lastPage {
				switch page {
				case .catalogDetails:
					return .nfts
					
				@unknown default:
					return .standard
				}
			}
		case .settings:
			if case .main = lastPage {
				return Config(
					interval: .aggressive,
					targets: [.profile]
				)
			}
			
			if case .profile(let page) = lastPage {
				switch page {
				case .editProfile:
					return Config(
						interval: .normal,
						targets: [.profile]
					)
				
				case .favoriteNFTs, .myNFTs:
					return .nfts
				
				@unknown default:
					return .standard
				}
			}
			
		case .statistics:
			if case .main = lastPage {
				return .stopped
			}
			
			if case .statistics(let page) = lastPage {
				switch page {
				case .nftCollection:
					return .nfts
					
				case .profile:
					return .stopped
					
				@unknown default:
					return .standard
				}
			}
			
		@unknown default:
			return .standard
		}
		
		return .standard
	}
	
	struct Target: OptionSet {
		let rawValue: Int
		static let profile    = Target(rawValue: 1 << 0)
		static let cart       = Target(rawValue: 1 << 1)
		static let currencies = Target(rawValue: 1 << 2)
		static let favourites = Target(rawValue: 1 << 3)
		static let purchased  = Target(rawValue: 1 << 4)
		
		static let all: Target = [
			.profile,
			.cart,
			.currencies,
			.favourites,
			.purchased
		]
		
		var description: String {
			var desc: [String] = []
			if contains(.profile) { desc.append("Profile") }
			if contains(.cart) { desc.append("Cart") }
			if contains(.currencies) { desc.append("Currencies") }
			if contains(.favourites) { desc.append("Favourites") }
			if contains(.purchased) { desc.append("Purchased") }
			return desc.isEmpty ? "None" : desc.joined(separator: ", ")
		}
	}

	enum Interval {
		case aggressive // 3s
		case normal     // 5s
		case relaxed    // 10s
		case paused     // ∞
		
		var duration: Duration {
			switch self {
			case .aggressive:
				.seconds(3)
			case .normal:
				.seconds(5)
			case .relaxed:
				.seconds(10)
			case .paused:
				.seconds(9999)
			}
		}
	}

	struct Config {
		let interval: Interval
		let targets: Target
		
		static let stopped = Config(interval: .paused, targets: [])
		static let standard = Config(interval: .normal, targets: .all)
		static let nfts = Config(
			interval: .aggressive,
			targets: [.favourites, .purchased]
		)
	}
}

final class BackgroundUpdater: Sendable {
	struct State: Sendable {
		var isForceUpdating = false
		var longPollingUpdateTask: Task<Void, Error>?
		var config = PollingState()
	}
	
	private let state = OSAllocatedUnfairLock(initialState: State())
	nonisolated private let syncableContainer: SynchronizableDIProtocol
	private let localStorage = L1Storage.shared
	
	init(syncableContainer: SynchronizableDIProtocol) {
		self.syncableContainer = syncableContainer
	}
}

// MARK: - BackgroundUpdater extensions
// --- navigation update ---
extension BackgroundUpdater {
	func didUpdateTab(_ newTab: Tab) {
		guard newTab != state.withLock(\.config.tab) else { return }
		state.withLock { $0.config.tab = newTab }
		managePollingState()
	}
	func didUpdatePath(_ newPath: [Page]) {
		guard newPath != state.withLock(\.config.path) else { return }
		state.withLock { $0.config.path = newPath }
		managePollingState()
	}
}

// MARK: - Logic & Config
private extension BackgroundUpdater {
	func managePollingState() {
		stopLongPollingUpdates()
		
		if state.withLock(\.config.currentConfig).interval != .paused {
			startLongPollingUpdates()
		}
	}
}

// --- methods
extension BackgroundUpdater {
	func startLongPollingUpdates() {
		stopLongPollingUpdates()
		
		state.withLock { state in
			state.longPollingUpdateTask = Task.detached(priority: .utility) { @Sendable [weak self] in
				guard !Task.isCancelled, let self else { return }
				let isAuthed = isAuthed()
				
				guard isAuthed, !Task.isCancelled else {
					print("auth error, skipping...")
					stopLongPollingUpdates()
					return
				}
				
				print("\n\(#function) starting...")
				try await runPolling()
			}
		}
	}
	
	func stopLongPollingUpdates() {
		print("\n\(#function) stopping...")
		state.withLock { state in
			state.longPollingUpdateTask?.cancel()
			state.longPollingUpdateTask = nil
		}
	}
	
	func performForceUpdate() async {
		guard !state.withLock(\.isForceUpdating) else { return }
		state.withLock { $0.isForceUpdating = true }
		
		stopLongPollingUpdates() // suspend
		
		defer {
			state.withLock { $0.isForceUpdating = false }
			startLongPollingUpdates()
		}
		
		guard isAuthed() else {
			print("auth error, skipping...")
			return
		}
		
		do {
			try await performUpdates()
		} catch {
			print("\n\(#function) error: \(error.localizedDescription)")
		}
	}
}

// --- helpers ---
private extension BackgroundUpdater {
	nonisolated func isAuthed() -> Bool {
		localStorage.value(forKey: Constants.isAuthedKey) ?? false
	}
	
	nonisolated func runPolling() async throws {
		while !Task.isCancelled {
			let config = state.withLock(\.config.currentConfig)
			
			if config.interval == .paused {
				break
			}
			
			guard !Task.isCancelled else { break }
			state.withLock { $0.config.isUpdating = true }
			
			do {
				try await performUpdates(with: config.targets)
			} catch is CancellationError {
				print("\n(#function) process killed by CancellationError")
				break
			} catch {
				print("\n\(#function) long polling update error: \(error.localizedDescription)")
			}
			
			state.withLock { $0.config.isUpdating = false }
			guard !Task.isCancelled else { break }
			try await Task
				.sleep(
					until: .now + config.interval.duration,
					tolerance: .seconds(0.5)
				)
		}
	}
	
	nonisolated func handleUpdateResultForTarget(
		_ target: PollingState.Target,
		checking targets: PollingState.Target,
		operation: @escaping @Sendable () async throws -> Void
	) async {
		if targets.contains(target) {
			do {
				try await operation()
			} catch is CancellationError {
				print("\(target.description) update was cancelled")
			} catch {
				print("\(target.description) update failed with: \(error.localizedDescription)")
			}
		}
	}
	
	nonisolated func performUpdates(with targets: PollingState.Target = .all) async throws {
		async let cartUpdate: Void = handleUpdateResultForTarget(
			.cart,
			checking: targets,
			operation: syncableContainer.cartSyncer.synchronize
		)
		
		async let currenciesUpdate: Void = handleUpdateResultForTarget(
			.currencies,
			checking: targets,
			operation: syncableContainer.currenciesSyncer.synchronize
		)
		
		async let profileUpdate: Void = handleUpdateResultForTarget(
			.profile,
			checking: targets,
			operation: syncableContainer.profileSyncer.synchronize
		)
		
		async let favouritesUpdate: Void = handleUpdateResultForTarget(
			.favourites,
			checking: targets,
			operation: syncableContainer.favoritesSyncer.synchronize
		)
		
		async let purchasedUpdate: Void = handleUpdateResultForTarget(
			.purchased,
			checking: targets,
			operation: syncableContainer.purchasesSyncer.synchronize
		)
		
		let _ = await (
			favouritesUpdate,
			purchasedUpdate,
			cartUpdate,
			currenciesUpdate,
			profileUpdate
		)
		
		print("\nBackgroundUpdater \(#function) done")
	}
}
