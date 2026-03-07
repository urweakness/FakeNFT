//
//  RequestHandlerPipeline.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//

import Swifter

struct RequestHandlerPipeline<T: RequestParsable> where T.ID == String {
	private let request: HttpRequest
	private let total: [T]
	private(set) var foundedItem: T?
	private(set) var itemsList: [T]?
	
	private var errorOccured = false
	
	init(request: HttpRequest, total: [T]) {
		self.request = request
		self.total = total
		itemsList = total
	}
	
	@discardableResult
	mutating func execute() -> RequestPayload {
		let payload = request.buildRequestPayload()
		
		performFiltrationIfNeeded(with: payload.filterID)
		performSortingIfNeeded(with: payload.sortingQueryValue)
		performPaginationIfNeeded(with: payload.pagination)
		
		return payload
	}
	
	// 1
	private mutating func performFiltrationIfNeeded(with filterID: String?) {
		guard !errorOccured, let filterID, !filterID.isEmpty else { return }
		
		if let item = total.first(where: { $0.id == filterID }) {
			foundedItem = item
		} else {
			errorOccured = true
			itemsList = nil
			foundedItem = nil
		}
	}
	
	// 2
	private mutating func performSortingIfNeeded(with sortingQueryValue: String?) {
		guard
			!errorOccured,
			let sortingQueryValue,
			!sortingQueryValue.isEmpty,
			let total = itemsList
		else { return }
		
		itemsList = T.sort(items: total, by: sortingQueryValue)
	}
	
	// 3
	private mutating func performPaginationIfNeeded(with pagination: PaginationPayload?) {
		guard
			!errorOccured,
			let pagination,
			pagination.size > 0 && pagination.page >= 0,
			let total = itemsList
		else { return }
		
		let paginator = PaginationManager(total: total, payload: pagination)
		guard let paginated = paginator.performPagination() else {
			itemsList = []
			return
		}
		
		itemsList = paginated
	}
}
