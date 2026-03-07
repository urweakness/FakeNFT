//
//  ProfileViewModel.swift
//  iOS-FakeNFT-Extended
//
//  Created by Pavel Seleznev on 12/18/25.
//

import Foundation

@MainActor
@Observable
final class ProfileViewModel {
	private(set) var profile = UserListItemResponse()
    
	private let service: ProfileDIContainerProtocol
    private let push: (Page) -> Void
    
    init(
		service: ProfileDIContainerProtocol,
        push: @escaping (Page) -> Void
    ) {
		self.service = service
        self.push = push
    }
}

// MARK: - ProfileViewModel Extensions
// --- updates ---
//extension ProfileViewModel {
//	func profileDidUpdate(_ notification: Notification) {
//		guard
//			let value = notification.userInfo?[Constants.profileStorageKey] as? ProfileContainerModel ???
//		else { return }
//		
//		profile = value
//	}
//	
//	func load() async {
//		let fetchedProfile = try await service.getProfile()
//		profile = .init(from: fetchedProfile)
//	}
//}

// --- routing ---
//extension ProfileViewModel {
//	func myNFTsTapped() {
//		push(.profile(.myNFTs(purchasedIDs)))
//	}
//	
//	func favoriteNFTsTapped() {
//		push(.profile(.favoriteNFTs(favoutiresIDs)))
//	}
//	
//	func editTapped() {
//		push(.profile(.editProfile(profile)))
//	}
//	
//	func websiteTapped() {
//		let urlString = profile.websiteURLString
//		guard !urlString.isEmpty else { return }
//		push(.aboutAuthor(urlString: urlString))
//	}
//}
