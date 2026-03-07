//
//  OnboardingSelection.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 30.01.2026.
//

import Foundation

enum OnboardingSelection: Int, CaseIterable {
//	case app, explore, fast, collect, free, compete, secure, cloudSync
	case app, fast, secure, free, cloudSync
}

// MARK: - OnboardingSelection Extensions
// --- helpers ---
extension OnboardingSelection {
	enum Direction {
		case next, prev
		
		var value: Int {
			switch self {
			case .next:
				1
			case .prev:
				-1
			}
		}
	}
	
	func page(_ type: Direction) -> Self {
		let index = rawValue + type.value
		if index >= 0 && index < Self.allCases.count {
			return Self.allCases[index]
		}
		return self
	}
	
	var isSymbol: Bool {
		switch self {
		case .app:
			false
		default:
			true
		}
	}
}

// --- data helpers ---
extension OnboardingSelection {
	var title: LocalizedStringResource {
		switch self {
		case .app:
			.aboutAppTitle
//		case .explore:
//			.onboardingExploreTitle
		case .fast:
			.aboutFastTitle
//		case .collect:
//			.onboardingCollectTitle
		case .free:
			.aboutFreeTitle
//		case .compete:
//			.onboardingCompeteTitle
		case .secure:
			.aboutSecureTitle
		case .cloudSync:
			.aboutCloudSyncTitle
		}
	}
	
	var body: LocalizedStringResource {
		switch self {
		case .app:
			.aboutApp
//		case .explore:
//			.onboardingExploreBody
		case .fast:
			.aboutFast
//		case .collect:
//			.onboardingCollectBody
		case .free:
			.aboutFree
//		case .compete:
//			.onboardingCompeteBody
		case .secure:
			.aboutSecure
		case .cloudSync:
			.aboutCloudSync
		}
	}
	
	var symbolName: String {
		switch self {
		case .app:
			"App Icon Small"
//		case .explore:
//			"onboardingExplore"
		case .fast:
			"gauge.with.dots.needle.100percent"
//		case .collect:
//			"onboardingCollect"
		case .free:
			"app.gift.fill"
//		case .compete:
//			"onboardingCompete"
		case .secure:
			"lock.shield.fill"
		case .cloudSync:
//			"bolt.horizontal.icloud.fill"
			"key.icloud.fill"
		}
	}
}

// --- identifiable conformance ---
extension OnboardingSelection: Identifiable {
	var id: Int { rawValue }
}
