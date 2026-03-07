//
//  ProfilePage.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 07.01.2026.
//


enum ProfilePage {
	case editProfile(ProfileResponse)
    case myNFTs(Set<String>)
    case favoriteNFTs(Set<String>)
}

// --- conformances ---
extension ProfilePage: CustomDebugStringConvertible {
	var debugDescription: String {
		switch self {
		case .editProfile:
			"editProfile"
		case .myNFTs:
			"myNFTs"
		case .favoriteNFTs:
			"favoriteNFTs"
		}
	}
}

extension ProfilePage: Identifiable {
	var id: String { "\(self)" }
}

extension ProfilePage: Hashable {
	static func == (lhs: Self, rhs: Self) -> Bool {
		lhs.hashValue == rhs.hashValue
	}
	
	func hash(into hasher: inout Hasher) {
		hasher.combine(id)
	}
}
