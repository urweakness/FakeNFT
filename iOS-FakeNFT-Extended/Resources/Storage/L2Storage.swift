//
//  L2Storage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 13.01.2026.
//

import Foundation

typealias Storable = Codable & Sendable

actor L2Storage {
	static let shared = L2Storage()
	
	private let fileManager = FileManager.default
	private let directoryURL: URL
	
	private let encoder: JSONEncoder = {
		let encoder = JSONEncoder()
		encoder.keyEncodingStrategy = .convertToSnakeCase
		encoder.dateEncodingStrategy = .iso8601
		return encoder
	}()
	private let decoder: JSONDecoder = {
		let decoder = JSONDecoder()
		decoder.keyDecodingStrategy = .convertFromSnakeCase
		decoder.dateDecodingStrategy = .iso8601
		return decoder
	}()
	
	init(directoryName: String = "L2Storage") {
		let base = fileManager.urls(
			for: .documentDirectory,
			in: .userDomainMask
		)[0]
		
		directoryURL = base.appendingPathComponent(directoryName)
		
		try? fileManager
			.createDirectory(
				at: directoryURL,
				withIntermediateDirectories: true
			)
	}
	
	func save<T: Storable>(_ object: T, fileName: String) throws {
		let fileURL = directoryURL.appendingPathComponent(fileName + ".json")
		let data = try encoder.encode(object)
		try data.write(to: fileURL, options: .atomic)
	}
	
	func load<T: Storable>(_ type: T.Type, fileName: String) -> T? {
		let fileURL = directoryURL.appendingPathComponent(fileName + ".json")
		guard let data = try? Data(contentsOf: fileURL) else { return nil }
		return try? decoder.decode(T.self, from: data)
	}
	
	func remove(fileName: String) throws {
		let fileURL = directoryURL.appendingPathComponent(fileName + ".json")
		if fileManager.fileExists(atPath: fileURL.path) {
			try fileManager.removeItem(at: fileURL)
		}
	}
	
	func removeAll() throws {
		if fileManager.fileExists(atPath: directoryURL.path) {
			try fileManager.removeItem(at: directoryURL)
		}
		try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
	}
}
