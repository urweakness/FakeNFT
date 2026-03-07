//
//  StatisticsProfileView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 08.12.2025.
//

import Observation

@MainActor
@Observable
final class StatisticsProfileViewModel {
	let model: UserListItemResponse
	private let push: (Page) -> Void
	
	init(
		model: UserListItemResponse,
		push: @escaping (Page) -> Void
	) {
		self.model = model
		self.push = push
	}
	
	func didTapProfileActionCell() {
		push(
			.statistics(
				.nftCollection(
					nftsIDs: model.nftsIDs,
					authorID: model.id,
					authorWebsiteURLString: model.websiteURLString
				)
			)
		)
	}
	
	func didTapAuthLinkButton() {
		push(.aboutAuthor(urlString: model.websiteURLString))
	}
}
