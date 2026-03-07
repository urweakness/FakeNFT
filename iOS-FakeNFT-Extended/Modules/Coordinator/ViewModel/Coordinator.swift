//
//  Coordinator.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.12.2025.
//

import SwiftUI

@Observable
@MainActor
final class Coordinator {
	private let secureStorage = AuthSecureStorage(service: Constants.userDataKeychainService)
	private let appContainer: AppContainer
	
	private var tab: Tab = .catalog {
		didSet {
			didUpdateTab(tab)
		}
	}
	private var path = [Page]() {
		didSet {
			didUpdatePath(path)
		}
	}
	private var sheet: Sheet?
	private var fullScreenCover: FullScreenCover?
	private var ratingViewIsPresented = false
	
	@ObservationIgnored private let didUpdatePath: ([Page]) -> Void
	@ObservationIgnored private let didUpdateTab: (Tab) -> Void
	
	init(
		appContainer: AppContainer,
		didUpdatePath: @escaping ([Page]) -> Void,
		didUpdateTab: @escaping (Tab) -> Void
	) {
		self.appContainer = appContainer
		self.didUpdatePath = didUpdatePath
		self.didUpdateTab = didUpdateTab
	}
}

// MARK: - Coordinator Extensions
// --- internal bindings ---
extension Coordinator {
	var bindingTab: Binding<Tab> {
		.init(
			get: { self.tab },
			set: { [weak self] in self?.tab = $0 }
		)
	}
	
	var bindingPath: Binding<[Page]> {
		.init(
			get: { self.path },
			set: { self.updatePath($0) }
		)
	}
	
	var bindingRatingViewIsPresented: Binding<Bool> {
		.init(
			get: { self.ratingViewIsPresented },
			set: { [weak self] in self?.updateRatingViewIsPresented($0) }
		)
	}
	
	var bindingSheet: Binding<Sheet?> {
		.init(
			get: { self.sheet },
			set: { [weak self] in self?.updateSheet($0) }
		)
	}
	
	var bindingsFullScreencover: Binding<FullScreenCover?> {
		.init(
			get: { self.fullScreenCover },
			set: { [weak self] in self?.updateFullScreencover($0) }
		)
	}
}

// --- private updaters ---
private extension Coordinator {
	func updatePath(_ newValue: [Page]) {
		print("Navigation path updated to: \(newValue.debugDescription)")
		var transaction = Transaction()
		transaction.disablesAnimations = true
		withTransaction(transaction) {
			path = newValue
		}
	}

	func updateRatingViewIsPresented(_ newValue: Bool) {
		print("ratingViewIsPresented is updated to: \(newValue)")
		ratingViewIsPresented = newValue
	}
	
	func updateSheet(_ newValue: Sheet?) {
		print("sheet is updated to: \(String(describing: newValue))")
		sheet = newValue
	}
	
	func updateFullScreencover(_ newValue: FullScreenCover?) {
		print("fullScreenCover is updated to: \(String(describing: newValue))")
		fullScreenCover = newValue
	}
}

// --- internal navigation ---
extension Coordinator {
	func push(_ page: Page) {
		path.append(page)
	}
	
	func pop() {
		path.removeLast()
	}
	
	func popToRoot() {
		path.removeLast(path.count - 1)
	}
}

// --- internal sheet managment ---
extension Coordinator {
	func present(_ sheet: Sheet) {
		self.sheet = sheet
	}
	
	func dismissSheet() {
		self.sheet = nil
	}
	
	func present(_ fullScreenCover: FullScreenCover) {
		self.fullScreenCover = fullScreenCover
	}
	
	func dismissFullScreenCover() {
		self.fullScreenCover = nil
	}
}

// --- internal view builders ---
extension Coordinator {
	@ViewBuilder
	func build(_ page: Page) -> some View {
		switch page {
		case .main:
			MainTabView(
				content: content,
				tab: bindingTab
			)
			
		case .aboutAuthor(let websiteURLString):
			AboutAuthorView(websiteURLString: websiteURLString)
			
		case let .nftDetail(nft, authorID, authorCollection, authorWebsiteURLString):
			NFTDetailView(
				model: nft,
				service: appContainer.makeNFTDetailDIContainer(),
				authorID: authorID,
				authorCollection: authorCollection,
				authorWebsiteURLString: authorWebsiteURLString,
				push: push,
				backAction: pop
			)

		case .profile(let profilePage):
			buildFlow(profilePage)

		case .catalog(let catalogFlow):
			buildFlow(catalogFlow)

		case .statistics(let statisticsFlow):
			buildFlow(statisticsFlow)
			
		case .cart(let cartFlow):
			buildFlow(cartFlow)
		}
	}
	
	@ViewBuilder
	func build(_ sheet: Sheet) -> some View {
		switch sheet {
		case .empty:
			EmptyView()
		}
	}
	
	@ViewBuilder
	func build(_ fullScreenCover: FullScreenCover) -> some View {
		switch fullScreenCover {
		case .empty:
			EmptyView()
		}
	}
}

// -- main tab view builder ---
extension Coordinator {
	@ViewBuilder
	func content(for tab: Tab) -> some View {
		switch tab {
//		case .profile:
//			ProfileView(
//				service: appContainer.makeProfileDIContainer(),
//				push: push
//			)
			
		case .catalog:
			CatalogView(
				service: appContainer.makeCatalogDIContainer(),
				push: push
			)
			
		case .cart:
			CartView(
				service: appContainer.makeCartDIContainer(),
				onSubmit: { [weak self] in self?.push(.cart(.paymentMethodChoose)) }
			)
			
		case .statistics:
			StatisticsView(
				service: appContainer.makeStatisticsDIContainer(),
				push: push
			)
		case .settings:
			SettingsView(
				service: appContainer.makeSettingsDIContainer(),
				deepLinkHandler: {_ in}
			)
		}
	}
}

// -- statistics flow builder
extension Coordinator {
	@ViewBuilder
	func buildFlow(_ page: StatisticsPage) -> some View {
		switch page {
		case .nftCollection(
			let nftsIDs,
			let authorID,
			let authorWebsiteURLString
		):
			StatisticsNFTCollectionView(
				initialNFTsIDs: nftsIDs,
				authorID: authorID,
				service: appContainer.makeNFTManagerDIContainer(),
				didTapDetail: { [weak self] model, authorCollection in
					self?.push(
						.nftDetail(
							model: model,
							authorID: authorID,
							authorCollection: authorCollection,
							authorWebsiteURLString: authorWebsiteURLString
						)
					)
				}
			)
			
		case .profile(let profile):
			StatisticsProfileView(
				push: push,
				model: profile
			)
		}
	}
}

// --- cart flow builder ---
private extension Coordinator {
	@ViewBuilder
	func buildFlow(_ page: CartPage) -> some View {
		switch page {
		case .paymentMethodChoose:
			PaymentMethodChooseView(
				service: appContainer.makePaymentDIContainer(),
				onComplete: { [weak self] in self?.push(.cart(.successPayment)) }
			)
			
		case .successPayment:
			SuccessPaymentView(backToCart: popToRoot)
		}
	}
}

// --- catalog flow builder ---
private extension Coordinator {
    @ViewBuilder
    func buildFlow(_ page: CatalogPage) -> some View {
        switch page {
        case .catalogDetails(let catalog):
            CatalogNFTCollectionView(
				backAction: pop,
				performAuthorSite: { [weak self] in self?.push(.aboutAuthor(urlString: $0)) },
                catalog: catalog,
				service: appContainer.makeNFTManagerDIContainer()
            )
        }
    }
}

// --- profile flow builder ---
private extension Coordinator {
    @ViewBuilder
    func buildFlow(_ page: ProfilePage) -> some View {
        switch page {
        case .editProfile(let profile):
            EditProfileView(
                profile: profile,
				service: appContainer.makeProfileDIContainer(),
                onCancel: pop
            )
        case .myNFTs(let ids):
			MyNFTView(
				service: appContainer.makeNFTManagerDIContainer(),
				initialNFTsIDs: ids
			)

        case .favoriteNFTs(let ids):
			FavoriteNFTView(
				service: appContainer.makeNFTManagerDIContainer(),
				initialNFTsIDs: ids
			)

        }
    }
}
