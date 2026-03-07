//
//  CurrenciesSynchronizer.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 20.01.2026.
//

import Foundation


protocol CurrenciesSynchronizerProtocol: Sendable, Synchronizable {
	var remoteProvider: CurrenciesRequestableProvider { get }
	var localProvider: CurrenciesDBProvider { get }
}

struct CurrenciesSynchronizer: CurrenciesSynchronizerProtocol {
	let remoteProvider: CurrenciesRequestableProvider
	let localProvider: CurrenciesDBProvider
	
	func synchronize() async throws {
		let remote = try await remoteProvider.getCurrencies(payload: .init())
		let local = try await localProvider.getCurrencies()
		
		let localIDs = Set(local.map(\.id))
		let remoteIDs = Set(remote.itemsIDs)
		
		let toAddIDs = remoteIDs.subtracting(localIDs)
		let toRemoveIDs = localIDs.subtracting(remoteIDs)
		let toUpdateIDs = localIDs.intersection(remoteIDs)
		
		guard !toAddIDs.isEmpty || !toRemoveIDs.isEmpty || !toUpdateIDs.isEmpty else { return }
		
		let newCurrencies = await fetchDetails(for: Array(toAddIDs))
		let updatedCurrencies = await fetchDetails(for: Array(toUpdateIDs))
		
		if !toRemoveIDs.isEmpty || !newCurrencies.isEmpty {
			try await localProvider
				.syncCurrencies(
					adding: newCurrencies,
					removingByIDs: Array(toRemoveIDs)
				)
		}
		
		if !updatedCurrencies.isEmpty {
			try await localProvider.updateExistingCurrencies(updatedCurrencies)
		}
		
		NotificationCenter.default.post(
			name: .currenciesDidUpdate,
			object: nil,
			userInfo: [
				BackgroundUpdateKey.currencies(.adding) : newCurrencies,
				BackgroundUpdateKey.currencies(.removal) : Array(toRemoveIDs)
			]
		)
	}
	
	private func fetchDetails(for ids: [String]) async -> [CurrencyResponse] {
		guard !ids.isEmpty else { return [] }
		
		var result = [CurrencyResponse]()
		
		for chunk in ids.chunked(into: 10) {
			let fetched = await withTaskGroup(
				of: CurrencyResponse?.self,
				returning: [CurrencyResponse].self
			) { group in
				for id in chunk {
					group.addTask(priority: .utility) {
						try? await remoteProvider.getCurrency(by: id)
					}
				}
				
				var result = [CurrencyResponse]()
				for await value in group {
					if let value {
						result.append(value)
					}
				}
				
				return result
			}
			
			result.append(contentsOf: fetched)
		}
		
		return result
	}
}
