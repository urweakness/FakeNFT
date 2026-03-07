//
//  ProfileSortActionsViewModifier.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 04.12.2025.
//

import SwiftUI

struct ProfileSortActionsViewModifier: ViewModifier {
    enum SortOption: String {
		case cost, rate, name
		var description: LocalizedStringResource {
			switch self {
			case .cost:
				.byCost
			case .rate:
				.byRating
			case .name:
				.byTitle
			}
		}
	}
	
	@Binding var activeSortOption: SortOption
	
	let placement: BaseConfirmationDialogTriggerPlacement
	
	func body(content: Content) -> some View {
		content
			.modifier(
				BaseConfirmationDialogViewModifier(
					placement: placement,
					title: .sorting,
					activeSortOption: activeSortOption.description,
					actions: {
						Group {
							Button {
								activeSortOption = .cost
							} label: {
								Text(.byCost)
								if activeSortOption == .cost {
									Image.checkmarkCircle
								}
							}
							Button {
								activeSortOption = .rate
							} label: {
								Text(.byRating)
								if activeSortOption == .rate {
									Image.checkmarkCircle
								}
							}
							Button {
								activeSortOption = .name
							} label: {
								Text(.byTitle)
								if activeSortOption == .name {
									Image.checkmarkCircle
								}
							}
						}
					}
				)
			)
	}
}
