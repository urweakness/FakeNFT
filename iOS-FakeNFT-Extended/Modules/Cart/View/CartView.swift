//
//  CartView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 24.12.2025.
//

import SwiftUI

struct CartView: View {
	private static let cartSortOptionKey: String = "cartSortOptionKey"
	
	@State private var viewModel: CartViewModel
	@StateObject private var debouncer = DebouncingViewModel()
	@AppStorage(cartSortOptionKey) private var sortOption: CartSortActionsViewModifier.SortOption = .name
	
	private let onSubmmit: () -> Void
	
	init(
		service: CartDIContainerProtocol,
		onSubmit: @escaping () -> Void
	) {
		_viewModel = .init(
			initialValue: .init(service: service)
		)
		
		self.onSubmmit = onSubmit
	}
	
	var body: some View {
		ZStack {
			Color.ypWhite.ignoresSafeArea()
			
			List(viewModel.filteredKeys, id: \.self) { key in
				let model = viewModel.nfts[key] ?? nil
				
				NFTCartCellView(
					model: model,
					cartAction: {
						viewModel.setNFTForRemoval(model)
					}
				)
				.listCellModifiers()
			}
			.listModifiers()
			.overlay(content: emptyCartView)
		}
		.animation(Constants.defaultAnimation, value: viewModel.filteredKeys)
		.task {
			debouncer.onDebounce = viewModel.onDebounce
			viewModel.setSortOption(sortOption, sortOption)
			await viewModel.loadCart()
		}
		.onReceive(
			NotificationCenter.default.publisher(for: .cartDidUpdate),
			perform: viewModel.didUpdateCart
		)
		.onChange(of: sortOption, viewModel.setSortOption)
		.safeAreaTopBackground()
		.applyCartSort(
			placement: .safeAreaTop,
			activeSortOption: $sortOption,
			searchText: $debouncer.text
		)
		.safeAreaInset(edge: .bottom, content: cartActionContent)
		.allowsHitTesting(!viewModel.removalApproveAlertIsPresented)
		.blur(radius: viewModel.removalApproveAlertIsPresented ? 40 : 0)
		.overlay(content: removalApproveContent)
//		.applyRepeatableAlert(
//			isPresented: $viewModel.dataLoadingErrorIsPresented,
//			message: .cantGetData,
//			didTapRepeat: viewModel.reloadCart
//		)
		.onDisappear(perform: viewModel.viewDidDissappear)
	}
}

// MARK: - CartView Extensions
// --- subviews ---
private extension CartView {
	@ViewBuilder
	private func emptyCartView() -> some View {
		if viewModel.nfts.count == 0 {
			EmptyContentView(type: .cart)
		}
	}
	
	private func cartActionContent() -> some View {
		CartBottomToolbar(
			nftCount: viewModel.nfts.count,
			costLabel: viewModel.cartCostLabel,
			performPayment: onSubmmit,
			isLoaded: viewModel.isLoaded
		)
	}
	
	@ViewBuilder
	private func removalApproveContent() -> some View {
		if viewModel.removalApproveAlertIsPresented {
			CartNFTRemovalApproveAlertView(
				model: viewModel.modelForRemoval,
				removeAction: {
					HapticPerfromer.shared.play(.notification(.success))
					viewModel.removeNFTFromCart()
					viewModel.nftDismissAction()
				},
				dismissAction: viewModel.nftDismissAction
			)
			.onAppear { HapticPerfromer.shared.play(.notification(.warning)) }
			.transition(.scale.combined(with: .opacity))
		}
	}
}

// MARK: - View helpers
private extension View {
	func listModifiers() -> some View {
		self
			.scrollContentBackground(.hidden)
			.listStyle(.plain)
			.listRowSpacing(32)
			.safeAreaPadding(.bottom)
			.scrollIndicators(.hidden)
			.scrollDismissesKeyboard(.interactively)
	}
	
	func listCellModifiers() -> some View {
		self
			.listRowBackground(Color.clear)
			.listRowInsets(.init())
			.listRowSeparator(.hidden)
	}
}

// MARK: - Preview
#if DEBUG
#Preview {
	@Previewable let service = AppContainer.debugMock.makeCartDIContainer()
	NavigationStack {
		CartView(
			service: service,
			onSubmit: {}
		)
//		.task(priority: .userInitiated) {
//			do {
//				let loaded = try await api.getOrder().nftsIDs
//				await nftService..replace(withLoaded: loaded)
//			} catch { print(error.localizedDescription) }
//		}
	}
}
#endif
