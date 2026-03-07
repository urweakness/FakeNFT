//
//  RequestPayload.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//


struct RequestPayload: Codable {
	let pagination: PaginationPayload?
	let sortingQueryValue: String?
	let filterID: String?
	let ids: [String]?
	
	init(pagination: PaginationPayload? = nil, sortingQueryValue: String? = nil, filterID: String? = nil, ids: [String]? = nil) {
		self.pagination = pagination
		self.sortingQueryValue = sortingQueryValue
		self.filterID = filterID
		self.ids = ids
	}
	
	var dict: [String: String?] {
		let page: String? = {
			if let value = pagination?.page {
				return "\(value)"
			} else {
				return nil
			}
		}()
		let size: String? = {
			if let value = pagination?.size {
				return "\(value)"
			} else {
				return nil
			}
		}()
		
		return [
			"page": page,
			"size": size,
			"sortingQueryValue": sortingQueryValue,
			"filterID": filterID,
			"ids": ids?.joined(separator: ",")
		]
	}
}