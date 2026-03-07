//
//  CatalogView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 04.12.2025.
//

import SwiftUI
import Metal

fileprivate let mockData: [CatalogCollectionItemResponse] = [.mock1, .mock2, .mock3, .mock1, .mock2, .mock3]

struct CatalogView: View {
	private static let catalogSortOptionKey: String = "catalogSortOptionKey"
	
	@State private var viewModel: CatalogViewModel
	@StateObject private var deboucner = DebouncingViewModel()
	@AppStorage(catalogSortOptionKey) private var sortOption: CatalogSortActionsViewModifier.SortOption = .name
	
	init(
		service: CatalogDIContainerProtocol,
		push: @escaping (Page) -> Void
	) {
		_viewModel = .init(
			initialValue: .init(
				service: service,
				push: push
			)
		)
	}
	
	var body: some View {
		ZStack {
			Color.ypWhite.ignoresSafeArea()
			
			ScrollView(.vertical) {
				LazyVStack(spacing: 16) {
					ForEach(viewModel.filteredKeys, id: \.self) { key in
						let item = viewModel.items[key] ?? nil
						
						CatalogCollectionCell(model: item)
							.equatable()
							.onTapGesture {
								viewModel.didSelectItem(item)
							}
							.scrollTransition(
								.interactive.animation(.bouncy)
							) { content, phase in
								let value = phase.value
								let shown = phase.isIdentity
								
								return content
									.scaleEffect(shown ? 1 : 0.9, anchor: value > 0 ? .top : .bottom)
									.offset(y: shown ? 1 : 20 * value)
							}
					}
				}
				.scrollTargetLayout()
				.animation(
					Constants.defaultAnimation,
					value: viewModel.filteredKeys
				)
			}
			.contentMargins(.bottom, 16, for: .scrollContent)
			.scrollContentBackground(.hidden)
			.scrollIndicators(.hidden)
			.scrollDismissesKeyboard(.interactively)
			.overlay {
				if viewModel.items.isEmpty {
					EmptyContentView(type: .nfts)
						.transition(.scale.combined(with: .opacity))
				}
			}
		}
		.onAppear {
			deboucner.onDebounce = viewModel.onDebounce
			viewModel.setSortOption(sortOption)
		}
		.task(priority: .userInitiated) {
			await viewModel.loadCollections()
		}
		.safeAreaTopBackground()
		.applyCatalogSort(
			placement: .safeAreaTop,
			activeSortOption: $sortOption,
			searchText: $deboucner.text
		)
		.applyRepeatableAlert(
			isPresented: $viewModel.errorIsPresented,
            message: .cantGetNFTCatalogs,
			didTapRepeat: {
				Task {
					await viewModel.loadCollections()
				}
			}
		)
		.onChange(of: sortOption) { viewModel.setSortOption(sortOption) }
	}
}

#Preview {
	@Previewable @State var presented = false
	
	CatalogView(
		service: AppContainer.debugMock.makeCatalogDIContainer(),
		push: {_ in}
	)
}
