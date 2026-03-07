//
//  StatisticsViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 08.12.2025.
//

import SwiftUI

import os

struct FilterableSortableList<T: RequestParsable, SortOption: Sendable>: Sendable where T.ID == String {
	struct State: Sendable {
		var list: [String : T]
		var visibleKeys: [String]
		var searchText: String
		var sortOption: SortOption
		
		init(
			list: [String : T] = [:],
			visibleKeys: [String] = [],
			searchText: String = "",
			sortOption: SortOption
		) {
			self.list = list
			self.visibleKeys = visibleKeys
			self.searchText = searchText
			self.sortOption = sortOption
		}
	}
	
	typealias ItemElement = Dictionary<String, T>.Element
	
	private(set) var state: OSAllocatedUnfairLock<State>
	private let sortComparator: @Sendable (ItemElement, ItemElement, SortOption) -> Bool
	private let filterPredicate: @Sendable (ItemElement, String) -> Bool
	
	init(
		state: OSAllocatedUnfairLock<State>,
		sortComparator: @Sendable @escaping (ItemElement, ItemElement, SortOption) -> Bool = { _, _, _ in false },
		filterPredicate: @Sendable @escaping (ItemElement, String) -> Bool = { _, _ in false }
	) {
		self.state = state
		self.sortComparator = sortComparator
		self.filterPredicate = filterPredicate
	}
	
	@MainActor
	func performBatchUpdates(with newItems: [T]) {
		let newData: [String : T] = newItems.reduce(into: [:]) { $0[$1.id] = $1 }
		
		let SC = sortComparator
		let FP = filterPredicate
		state.withLock { state in
			state.list.merge(newData, uniquingKeysWith: { $1 })
			
			state.visibleKeys = state
				.list
				.sorted { SC($0, $1, state.sortOption) }
				.filter { FP($0, state.searchText) }
				.map(\.key)
		}
	}
	
	private func sortItems() {
		let SC = sortComparator
		
		state.withLock { state in
			state.visibleKeys = state
				.list
				.sorted { SC($0, $1, state.sortOption) }
				.map(\.key)
		}
	}
	
	private func filterItems() {
		let FP = filterPredicate
		
		state.withLock { state in
			state.visibleKeys = state
				.list
				.filter { FP($0, state.searchText) }
				.map(\.key)
		}
	}
	
	mutating func clearList() {
		state.withLock {
			$0.list.removeAll()
			$0.visibleKeys.removeAll()
		}
	}
	
	func onFilterChanged(_ newValue: String) {
		state.withLock { $0.searchText = newValue }
		filterItems()
	}
	
	func onSortChanged(_ newValue: SortOption) {
		state.withLock { $0.sortOption = newValue }
		sortItems()
	}
}

@MainActor
@Observable
final class StatisticsViewModel {
	typealias SortOption = StatisticsSortActionsViewModifier.SortOption
	
	private(set) var data: FilterableSortableList<UserListItemResponse, SortOption>
	private let imageLoader = ImageLoadingWithCacheService.shared
	private let service: StatisticsDIContainerProtocol
	private let push: (Page) -> Void
	
	private(set) var isLoading = false
	private(set) var isRefreshing = false
	private var currentPage = 0
	var dataLoadingErrorIsPresented = false
	var searchText = ""
	
	var currenctSortOption: SortOption = .name
	
	init(
		service: StatisticsDIContainerProtocol,
		push: @escaping (Page) -> Void
	) {
		self.service = service
		self.push = push
		self.data = .init(state: .init(initialState: .init(sortOption: .name)))
		self.data = .init(
			state: .init(initialState: .init(sortOption: currenctSortOption)),
			sortComparator: usersSortComparator,
			filterPredicate: filterApplier
		)
	}
}

// MARK: - StatisticsViewModel Extensions
// --- internal helpers ---
extension StatisticsViewModel {
	func didTapUserCell(for user: UserListItemResponse?) {
		guard let user else { return }
		
		HapticPerfromer.shared.play(.impact(.soft))
		push(.statistics(.profile(profile: user)))
	}
	
	func onDebounce(_ searchText: String) {
		self.searchText = searchText
		
		data.onFilterChanged(searchText)
	}
	
	nonisolated
	private func loadNewUsers(using ids: [String]) async -> [UserListItemResponse] {
		var results = [UserListItemResponse]()
		let chunks = ids.chunked(into: 10)
		guard !Task.isCancelled else { return [] }
		
		for chunk in chunks {
			let tmpResult = await withTaskGroup(
				of: UserListItemResponse?.self,
				returning: [UserListItemResponse].self
			) { group in
				for id in chunk {
					guard !Task.isCancelled else { return [] }
					
					group.addTask {
						guard !Task.isCancelled else { return nil }
						let task = Task<UserListItemResponse?, Never> { @MainActor [weak self] in
							guard !Task.isCancelled, let self else { return nil }
							return try? await service.provider.getUser(id: id)
						}
						
						return await task.value
					}
				}
				
				var _results = [UserListItemResponse]()
				for await value in group {
					if let value {
						_results.append(value)
					}
				}
				
				return _results
			}
			
			guard !Task.isCancelled else { return [] }
			results.append(contentsOf: tmpResult)
		}
		
		return results
	}
	
	@Sendable nonisolated
	func loadNextUsersPage(onAppear: Bool = false) async {
		let currentPage = await currentPage
		guard (onAppear && currentPage == 0) || !onAppear else { return }
		
		var sortingQueryValue: String?
		await MainActor.run {
			sortingQueryValue = currenctSortOption.rawValue
			isLoading = true
		}
		
		do {
			let payload = RequestPayload(
				pagination: .init(page: currentPage, size: 3),
				sortingQueryValue: sortingQueryValue
			)
			
			let newUsersData = try await service.provider.getUsers(payload: payload)
			let newUsersIDs = newUsersData.itemsIDs
			let newUsersPage = newUsersData.page
			
			let newUsers = await loadNewUsers(using: newUsersIDs)
			
			await MainActor.run {
				data.performBatchUpdates(with: newUsers)
//				users.append(
//					contentsOf: newUsers
//						.sorted(by: usersSortComparator)
//						.filter(filterApplier)
//				)
				self.currentPage = newUsersPage + 1
				isLoading = false
			}
			
		} catch {
			await MainActor.run {
				isLoading = false
				onError(error)
			}
		}
	}
	
	@Sendable
	func resetUsers() async {
		guard !data.state.withLock(\.list.isEmpty) else { return }
		
		HapticPerfromer.shared.play(.impact(.light))
		
		if data.state.withLock(\.visibleKeys.count) < 9 { // on search filter active | load more
			await loadNextUsersPage()
			return
		}
		
		isRefreshing = true
		
		defer { isRefreshing = false }

		guard currentPage > 0 else {
//			data.list.sort(by: usersSortComparator)
			return
		}
		currentPage = 0
		data.clearList()
		await loadNextUsersPage()
	}
	
	func setSortOption(_ option: SortOption) {
		HapticPerfromer.shared.play(.impact(.light))
		
		currenctSortOption = option
		data.onSortChanged(option)
		
		Task(priority: .userInitiated) {
			await resetUsers()
		}
	}
}

// --- private helpers ---
private extension StatisticsViewModel {
	nonisolated
	func usersSortComparator(
			_ lhs: Dictionary<String, UserListItemResponse>.Element,
			_ rhs: Dictionary<String, UserListItemResponse>.Element,
			using sortOption: SortOption
		) -> Bool
	{
		switch sortOption {
		case .rate:
			return lhs.value.rating > rhs.value.rating
		case .name:
			let lhsPriority = comparatorPriority(lhs.value.name)
			let rhsPriority = comparatorPriority(rhs.value.name)
			
			if lhsPriority != rhsPriority {
				return lhsPriority < rhsPriority
			}
			
			return lhs.value.name.localizedStandardCompare(rhs.value.name) == .orderedAscending
		}
	}
	
	nonisolated
	func filterApplier(
		_ model: Dictionary<String, UserListItemResponse>.Element,
		using searchText: String
	) -> Bool {
		searchText.isEmpty || model.value.name.localizedCaseInsensitiveContains(searchText)
	}
	
	func onError(_ error: Error) {
		guard !(error is CancellationError) else { return }
		
		HapticPerfromer.shared.play(.notification(.error))
		
		withAnimation(Constants.defaultAnimation) {
			dataLoadingErrorIsPresented = true
		}
	}
}
