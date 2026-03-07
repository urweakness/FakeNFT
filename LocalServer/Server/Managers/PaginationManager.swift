//
//  PaginationManager.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//


struct PaginationManager<T> {
	let total: [T]
	let payload: PaginationPayload
	
	func performPagination() -> [T]? {
		guard payload.size > 0 else { return total }
		
		let startIndex = payload.page * payload.size
		
		if total.isEmpty && payload.page == 0 { return [] }
		
		if startIndex >= total.count { return nil }
		
		let endIndex = min(startIndex + payload.size, total.count)
		
		return Array(total[startIndex..<endIndex])
	}
}