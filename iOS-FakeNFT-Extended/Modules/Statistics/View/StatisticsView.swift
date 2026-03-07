//
//  StatisticsView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 04.12.2025.
//

import SwiftUI

struct StatisticsView: View {
	private static let statisticsSortOptionKey: String = "statisticsSortOptionKey"
	
	@State private var viewModel: StatisticsViewModel
	@StateObject private var debouncer = DebouncingViewModel()
	@AppStorage(statisticsSortOptionKey) private var sortOption: StatisticsSortActionsViewModifier.SortOption = .rate
	
	init(
		service: StatisticsDIContainerProtocol,
		push: @escaping (Page) -> Void
	) {
		_viewModel = .init(
			initialValue: .init(
				service: service,
				push: push
			)
		)
		
		if sortOption != viewModel.currenctSortOption {
			viewModel.setSortOption(sortOption)
		}
	}
	
	var body: some View {
		ZStack(alignment: .top) {
			Color.ypWhite.ignoresSafeArea()
			
			let visibleKeys = viewModel.data.state.withLock(\.visibleKeys)
			List(visibleKeys, id: \.self) { key in
				let user = viewModel.data.state.withLock { $0.list[key] } ?? nil
				
				UserListCell(model: user)
					.task(id: key) {
						if key == visibleKeys.last {
							await viewModel.loadNextUsersPage()
						}
					}
					.onTapGesture { viewModel.didTapUserCell(for: user) }
					.listCellModifiers()
			}
			.animation(.default, value: visibleKeys)
			.refreshable {
				await viewModel.resetUsers()
			}
			.listModifiers()
			.overlay(content: loadingView)
		}
		.task {
			await viewModel.loadNextUsersPage(onAppear: true)
		}
		.toolbar(.hidden)
		.safeAreaTopBackground()
		.applyStatisticsSort(
			placement: .safeAreaTop,
			activeSortOption: $sortOption,
			searchText: $debouncer.text
		)
		.onChange(of: sortOption) { oldValue, newValue in
			guard oldValue != sortOption else { return }
			viewModel.setSortOption(sortOption)
		}
		.onAppear {
			debouncer.onDebounce = viewModel.onDebounce
		}
		.applyRepeatableAlert(
			isPresented: $viewModel.dataLoadingErrorIsPresented,
			message: .cantGetUsersData,
			didTapRepeat: {
				Task(priority: .userInitiated) {
					await viewModel.loadNextUsersPage()
				}
			}
		)
	}
	
	private func loadingView() -> some View {
		LoadingView(loadingState: viewModel.isLoading ? .loading : .idle)
	}
}

private extension View {
	func listCellModifiers() -> some View {
		self
			.listRowSeparator(.hidden)
			.listRowInsets(.init())
			.listRowBackground(Color.clear)
			.padding(.horizontal)
	}
	
	func listModifiers() -> some View {
		self
			.scrollDismissesKeyboard(.interactively)
			.scrollIndicators(.hidden)
			.safeAreaPadding(.bottom)
			.listRowSpacing(16)
			.scrollContentBackground(.hidden)
			.environment(\.defaultMinListRowHeight, 0)
			.listStyle(.plain)
	}
}

#if DEBUG
#Preview {
	StatisticsView(
		service: AppContainer.debugMock.makeStatisticsDIContainer(),
		push: {_ in}
	)
}
#endif
