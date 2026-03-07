//
//  OnboardingViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 30.01.2026.
//

import SwiftUI

@MainActor
@Observable
final class OnboardingViewModel {
	private(set) var page: OnboardingSelection = .app
	private(set) var scrollState = ScrollState.some(.idle)
	private(set) var progress = CGFloat.zero
	private(set) var offset = CGFloat.zero
	private(set) var chainShown = true
	var radius = CGFloat.zero
}


// MARK: - OnboardingViewModel Extensions
// --- methods ---
extension OnboardingViewModel {
	func onScrollGeometryChange(
		_ old: CGFloat,
		_ new: CGFloat,
		_ width: CGFloat
	) {
		let pageOffset = new / width
		let pageIndex = CGFloat(page.id)
		offset = new
		progress = pageOffset - pageIndex
		
		guard scrollState.isUserInteraction else { return }
		let newState = ScrollState.interacting(old > new ? .backward : .forward)
		if scrollState != newState {
			self.scrollState = newState
		}
	}
	
	func scrollPhaseDidChange(_ newPhase: ScrollPhase, _ width: CGFloat) {
		scrollState = .some(newPhase)
		
		if newPhase == .idle {
			withAnimation(Constants.defaultAnimation) {
				progress = 0
				trySetPage(width: width)
			}
			chainShown = true
		}
		
		guard newPhase == .decelerating else { return }
		trySetPage(width: width)
	}
	
	func parsePageBody(_ resource: LocalizedStringResource) -> AttributedString {
		let rawString = String(localized: resource)
		var finalString = AttributedString()
		
		let texts = rawString.split(separator: "\\n")
		let words = texts.map { $0.split(separator: " ") }
		
		for text in words {
			for wordSubsequence in text {
				let originalWord = String(wordSubsequence)
				let isBold = originalWord.contains("!")
				let cleanWord = originalWord.replacingOccurrences(of: "!", with: "")
				
				guard !cleanWord.isEmpty else { continue }
				
				var attributedWord = AttributedString(cleanWord)
				
				if isBold {
					attributedWord.font =
						.system(.body, design: .rounded, weight: .bold)
				} else {
					attributedWord.font =
						.system(.body, design: .rounded, weight: .light)
				}
				
				if !finalString.characters.isEmpty {
					finalString.append(AttributedString(" "))
				}
				
				finalString.append(attributedWord)
			}
			
			finalString.append(AttributedString("\n"))
		}
		
		return finalString
	}
	
	private func trySetPage(width: CGFloat) {
		let offset = offset - width * CGFloat(page.id)
		let mid = width / 2
		let index: Int
		if offset > mid {
			index = page.id + 1
		} else if offset < -mid {
			index = page.id - 1
		} else {
			index = page.id
		}
		
		guard index != page.id, let newPage = OnboardingSelection(rawValue: index) else { return }
		chainShown = false
		page = newPage
	}
}

// --- model ---
extension OnboardingViewModel {
	enum ScrollState: Equatable {
		case interacting(Direction)
		case some(ScrollPhase)
		
		enum Direction {
			case forward
			case backward
		}
		
		var isUserInteraction: Bool {
			switch self {
			case .interacting:
				return true
			case .some(let scrollPhase):
				if case .interacting = scrollPhase {
					return true
				}
				return false
			}
		}
	}
}
