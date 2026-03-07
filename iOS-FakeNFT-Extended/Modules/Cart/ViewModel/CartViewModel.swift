//
//  CartViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 24.12.2025.
//

import SwiftUI

@Observable
@MainActor
final class CartViewModel {
	typealias SortOption = CartSortActionsViewModifier.SortOption
	
	private var sortOption: SortOption = .cost
	private(set) var nfts = [String : NFTModelContainer?]()
	private var sortedKeys = [String]()
	private(set) var isLoaded = false
	private(set) var filteredKeys = [String]()
	
	private var updatingTask: Task<Void, Never>?
	
	private(set) var removalApproveAlertIsPresented = false
	private(set) var modelForRemoval: NFTModelContainer?
	var dataLoadingErrorIsPresented = false
	var searchText = ""
	
	private let service: CartDIContainerProtocol
	
	private let cartPingInterval: Duration = .seconds(5)
	
	init(service: CartDIContainerProtocol) {
		self.service = service
	}
}

// MARK: - CartViewModel Extensions
// --- internal helpers ---
extension CartViewModel {
	func onDebounce(_ searchText: String) {
		self.searchText = searchText
		
		if isLoaded {
			applyFilter()
		}
	}
	
	func setSortOption(_: SortOption, _ option: SortOption) {
		HapticPerfromer.shared.play(.impact(.light))
		sortOption = option
		
		if isLoaded {
			applySort()
		}
	}
	
	func viewDidDissappear() {
		clearNftsLoadTask()
	}
	
	func didUpdateCart(_ notification: Notification) {
		guard
			let adding = notification.userInfo?[BackgroundUpdateKey.cart(.adding)] as? [String],
			let removal = notification.userInfo?[BackgroundUpdateKey.cart(.removal)] as? [String]
		else { return }
		
		updatingTask?.cancel()
		updatingTask = Task.detached(priority: .utility) { [weak self] in
			guard let self else { return }
			do {
				let stored = try await service.getCartNFTs().filter { adding.contains($0.id) }
				try await performCartUpdateIfNeeded(
					removal: removal,
					adding: adding,
					stored: stored
				)
			} catch {
				onCartUpdateError(error)
			}
		}
	}
	
	func loadCart() async {
		do {
			let ids = Set(try await service.storage.getCartItemIDs())
			let stored = try await service.getCartNFTs().filter { ids.contains($0.id) }
			try await performCartUpdateIfNeeded(
				removal: [],
				adding: Array(ids),
				stored: stored
			)
		} catch {
			onCartUpdateError(error)
		}
	}
	
	nonisolated
	func onCartUpdateError(_ error: Error) {
		#warning("TODO: on error todo")
		print("CART_ERROR --> " + error.localizedDescription)
	}
	
	nonisolated
	func performCartUpdateIfNeeded(
		removal: [String],
		adding: [String],
		stored: [NFTResponse]
	) async throws {
		var anyChange = false
		if !removal.isEmpty {
			anyChange = true
			
			await MainActor.run {
				removal.forEach { nfts.removeValue(forKey: $0) }
				sortedKeys.removeAll(where: { removal.contains($0) })
				filteredKeys.removeAll(where: { removal.contains($0) })
			}
		}
		
		if !adding.isEmpty {
			anyChange = true
			
			let task = Task { @MainActor in
				nfts.reserveCapacity(nfts.count + adding.count)
				for id in adding {
					if let stored = stored.first(where: { $0.id == id }) {
						let isOwned = await service.isOwned(id: stored.id)
						let isFavorite = await service.isFavorite(id: stored.id)
						
						nfts.updateValue(
							.init(
								nft: stored,
								isFavorite: isFavorite,
								isInCart: true,
								isOwned: isOwned
							),
							forKey: id
						)
					} else {
						nfts.updateValue(.none, forKey: id)
					}
					if !sortedKeys.contains(id) {
						sortedKeys.append(id)
					}
					if !filteredKeys.contains(id) {
						filteredKeys.append(id)
					}
				}
			}
			
			await task.value
		}
		
		if anyChange {
			await HapticPerfromer.shared.play(.selection)
		}
		
		await loadNilNFTsIfNeeded(stored: stored)
	}

	nonisolated
	func loadNilNFTsIfNeeded(stored: [NFTResponse]) async {
		var unloaded = [String]()

		await MainActor.run {
			
			unloaded = nfts.filter{ $0.value == nil }.map(\.key)
			
			guard !unloaded.isEmpty else {
				if !sortedKeys.isEmpty && !isLoaded {
					applySort()
					isLoaded = true
				}
				return
			}
		}
		
		let chunks = unloaded.chunked(into: 6)
		
		for chunk in chunks {
			guard !Task.isCancelled else { return }
			
			let results = await withTaskGroup(
				of: NFTResponse?.self,
				returning: [NFTResponse].self
			) { group in
				
				for id in chunk {
					group.addTask {
						guard !Task.isCancelled else { return nil }
						let task = Task { @MainActor [weak self] in
							return try? await self?.service.getNFT(by: id)
						}
						return await task.value
					}
				}
				
				var collected = [NFTResponse]()
				for await nft in group {
					if let nft {
						collected.append(nft)
					}
				}
				
				return collected
			}
			
			var _results = [String : NFTModelContainer?]()
			results.forEach {
				_results.updateValue(
					.init(
						nft: $0,
						isFavorite: false,
						isInCart: true,
						isOwned: false
					),
					forKey: $0.id
				)
			}
			
			let task = Task { @MainActor in
				for res in _results {
					if let value = res.value {
						let isOwned = await service.isOwned(id: value.id)
						let isFavorite = await service.isFavorite(id: value.id)
						
						nfts.updateValue(
							.init(
								nft: value.nft,
								isFavorite: isFavorite,
								isInCart: true,
								isOwned: isOwned
							),
							forKey: res.key
						)
					} else {
						nfts.updateValue(
							nil,
							forKey: res.key
						)
					}
				}
			}
			
			await task.value
		}
		
		guard !Task.isCancelled else { return }
		
		await MainActor.run {
			let failedCount = nfts.filter{ $0.value == nil }.count
			if failedCount > 0 {
				dataLoadingErrorIsPresented = true
			} else {
				applySort()
				isLoaded = true
			}
		}
	}
}

// --- appliers ---
private extension CartViewModel {
	func applyFilter() {
		filteredKeys = sortedKeys
			.filter {
				guard !searchText.isEmpty else { return true }
				guard let item = nfts[$0] ?? nil else { return false }
				return item.nft.name.localizedStandardContains(searchText)
			}
	}
	
	func applySort() {
		sortedKeys
			.sort { lhsKey, rhsKey in
				guard
					let lhs = nfts[lhsKey] ?? nil,
					let rhs = nfts[rhsKey] ?? nil
				else {
					return false
				}
				
				return sortComparator(lhs, rhs)
			}
		
		filteredKeys = sortedKeys
	}
}

// --- private helpers ---
private extension CartViewModel {
	func sortComparator(_ lhs: NFTModelContainer?, _ rhs: NFTModelContainer?) -> Bool {
		guard let lhs, let rhs else { return false }
		
		switch sortOption {
		case .name:
			let lhsPriority = comparatorPriority(lhs.nft.name)
			let rhsPriority = comparatorPriority(rhs.nft.name)
			
			if lhsPriority != rhsPriority {
				return lhsPriority < rhsPriority
			}
			
			return lhs.nft.name.localizedStandardCompare(rhs.nft.name) == .orderedAscending
		case .cost:
			return lhs.nft.price.isLess(than: rhs.nft.price)
		case .rate:
			return lhs.nft.rating < rhs.nft.rating
		}
	}
	
//	func waitPolling() async throws {
//		try await Task.sleep(for: cartPingInterval)
//	}
	
	func onError(_ error: Error) {
		guard !(error is CancellationError) else { return }
		
		HapticPerfromer.shared.play(.notification(.error))
		
		withAnimation(Constants.defaultAnimation) {
			dataLoadingErrorIsPresented = true
		}
	}
	
	func clearNftsLoadTask() {
		updatingTask?.cancel()
		updatingTask = nil
	}
}

// --- data getters ---
extension CartViewModel {
	private var cartCost: Decimal {
		nfts.compactMap(\.value?.nft.price).reduce(0, +)
	}
	
	var cartCostLabel: String {
		cartCost
			.formatted(
				.currency(code: "ETH")
				.precision(.fractionLength(2))
			)
			.description
	}
}

// --- nft removal actions ---
extension CartViewModel {
	func setNFTForRemoval(_ nft: NFTModelContainer?) {
		withAnimation(Constants.defaultAnimation) {
			modelForRemoval = nft
			removalApproveAlertIsPresented = true
		}
	}
	
	func nftDismissAction() {
		withAnimation(Constants.defaultAnimation) {
			modelForRemoval = nil
			removalApproveAlertIsPresented = false
		}
	}
	
	func removeNFTFromCart() {
		guard let modelForRemoval else { return }
		
//		filteredKeys.removeAll(where: { $0 == modelForRemoval.id })
//		sortedKeys.removeAll(where: { $0 == modelForRemoval.id })
//		nfts.removeValue(forKey: modelForRemoval.id)
//		Task(priority: .userInitiated) {
//			try await service.removeFromCart(nftID: modelForRemoval.id)
//		}
	}
}
