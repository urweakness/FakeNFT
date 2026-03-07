//
//  QuerySortable.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.01.2026.
//


protocol QuerySortable {
	static func sort(items: [Self], by query: String) -> [Self]
}

extension QuerySortable {
	static func sort(items: [Self], by query: String) -> [Self] { items }
}

enum QueryField: String {
	case page, size
	case sorting
	case id
	case ids
}