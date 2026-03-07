//
//  String+Extensions.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 31.01.2026.
//

import Foundation

extension String {
	func formatPhoneNumber(with phoneNumber: String) -> String {
		guard !phoneNumber.isEmpty else { return self }
		
		let cleanNumber = phoneNumber.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
		
		var result = ""
		var startIndex = startIndex
		let endIndex = endIndex
		
		for char in self where startIndex < endIndex {
			if char == "_" && startIndex < cleanNumber.endIndex {
				result.append(cleanNumber[startIndex])
				startIndex = cleanNumber.index(after: startIndex)
			} else {
				result.append(char)
			}
		}
		
		return result
	}
}
