//
//  RootPage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.01.2026.
//


enum RootPage: Hashable {
	case splash
	case onboarding
	case auth
	case main
}

extension RootPage: CustomDebugStringConvertible {
	var debugDescription: String {
		switch self {
		case .splash:
			"splash"
		case .onboarding:
			"onboarding"
		case .auth:
			"authorization"
		case .main:
			"main"
		}
	}
}

extension RootPage: Identifiable {
	var id: String { "\(self)" }
}
