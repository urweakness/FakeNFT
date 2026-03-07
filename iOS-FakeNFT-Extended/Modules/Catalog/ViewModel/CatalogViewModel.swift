//
//  CatalogViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Nikita Khon on 22.12.2025.
//

import Observation

@MainActor
@Observable
final class CatalogViewModel {
    typealias SortOption = CatalogSortActionsViewModifier.SortOption
    
	private(set) var filteredKeys = [String]()
	private var sortedKeys = [String]()
	private(set) var items = [String: CatalogCollectionItemResponse?]()

	var errorIsPresented = false
    
	private let service: CatalogDIContainerProtocol
    private let push: (Page) -> Void
    
    private var currentSortOption: SortOption = .name
	private var searchText = ""
    
    init(
		service: CatalogDIContainerProtocol,
        push: @escaping (Page) -> Void
    ) {
		self.service = service
        self.push = push
    }
}

// MARK: - CatalogViewModel Extensions
// --- helpers ---
extension CatalogViewModel {
	func setSortOption(_ option: SortOption) {
		currentSortOption = option
	}
	
	func onDebounce(_ text: String) {
		searchText = text
	}
	
	func didSelectItem(_ item: CatalogCollectionItemResponse?) {
		guard let item else { return }
		push(.catalog(.catalogDetails(catalog: item)))
	}
	
	func loadCollections() async {
		do {
			#warning("TODO: parametrize")
			let payload = RequestPayload(
				pagination: .init(page: 0, size: 10),
				sortingQueryValue: CatalogCollectionItemResponse.SortingKeys.nameAsc.rawValue
			)
			
			let collectionsIDs = try await service.provider.getCollectionsIDs(payload: payload).itemsIDs
			
			sortedKeys = collectionsIDs
			filteredKeys = collectionsIDs
			
			collectionsIDs.forEach {
				items.updateValue(.none, forKey: $0)
			}
			
			let collections = await loadCollections(by: collectionsIDs)
			
			collections.forEach {
				items.updateValue($0, forKey: $0.id)
			}
			
			sortedKeys = collections
				.sorted(by: collectionsSortComparator)
				.map(\.id)
			
			filteredKeys = collections
				.filter {
					$0.name.lowercased().contains(searchText.lowercased()) || searchText.isEmpty
				}
				.map(\.id)
		} catch is CancellationError {
			return
		} catch {
			errorIsPresented = true
			print("\nFailed to load collections: \(error.localizedDescription)")
		}
	}
}

// ---- helpers ---
private extension CatalogViewModel {
	func collectionsSortComparator(
		_ first: CatalogCollectionItemResponse,
		_ second: CatalogCollectionItemResponse
	) -> Bool {
		switch currentSortOption {
		case .name:
			first.name.localizedStandardCompare(second.name) == .orderedAscending
		case .nftCount:
			Set(first.nftsIDs).count > Set(second.nftsIDs).count
		}
	}
	
	func loadCollection(by id: String) async -> CatalogCollectionItemResponse? {
		try? await service.provider.getCollection(by: id)
	}
	
	func loadCollections(by ids: [String]) async -> [CatalogCollectionItemResponse] {
		await withTaskGroup(
			of: CatalogCollectionItemResponse?.self,
			returning: [CatalogCollectionItemResponse].self
		) { group in
			guard !Task.isCancelled else { return [] }
			
			for id in ids {
				guard !Task.isCancelled else { return [] }
				
				group.addTask(priority: .utility) { [weak self] in
					guard !Task.isCancelled else { return nil }
					return await self?.loadCollection(by: id)
				}
			}
			
			var result = [CatalogCollectionItemResponse]()
			for await value in group {
				if let value {
					result.append(value)
				}
			}
			
			return result
		}
	}
}
