//
//  CatalogSortActionsViewModifier.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 04.12.2025.
//

import SwiftUI

struct CatalogSortActionsViewModifier: ViewModifier {
    enum SortOption: String {
        case name, nftCount
        var description: LocalizedStringResource {
            switch self {
            case .name:
                .byTitle
            case .nftCount:
                .byNFTQuantity
            }
        }
    }
    
    let placement: BaseConfirmationDialogTriggerPlacement
	@Binding var searchText: String
    @Binding var activeSortOption: SortOption
    
    func body(content: Content) -> some View {
        content
            .modifier(
                BaseConfirmationDialogViewModifier(
					needsSearchBar: true,
					searchText: $searchText,
                    placement: placement,
                    title: .sorting,
                    activeSortOption: activeSortOption.description,
                    actions: {
                        Group {
							Button {
                                activeSortOption = .name
							} label: {
								Text(.byTitle)
								if activeSortOption == .name {
									Image.checkmarkCircle
								}
							}
                            Button {
                                activeSortOption = .nftCount
							} label: {
								Text(.byNFTQuantity)
								if activeSortOption == .nftCount {
									Image.checkmarkCircle
								}
							}
                        }
                    }
                )
            )
    }
}
