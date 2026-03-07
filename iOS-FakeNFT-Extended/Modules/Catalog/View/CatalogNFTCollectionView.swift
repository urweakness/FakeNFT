//
//  CatalogNFTCollectionView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Nikita Khon on 23.12.2025.
//

import SwiftUI

fileprivate let coverImageWidthHeightRatio: CGFloat = 0.75

struct CatalogNFTCollectionView: View {
	private let catalog: CatalogCollectionItemResponse
	private let service: NFTManagableDIProtocol
	private let performAuthorSite: (String) -> Void
	private let backAction: () -> Void
	
	@State private var topToolbarIsVisible = false
	@State private var bottomToolbarIsVisible = false
	
	init(
		backAction: @escaping () -> Void,
		performAuthorSite: @escaping (String) -> Void,
		catalog: CatalogCollectionItemResponse,
		service: NFTManagableDIProtocol
	) {
		self.catalog = catalog
		self.performAuthorSite = performAuthorSite
		self.service = service
		self.backAction = backAction
	}
	
	var body: some View {
		GeometryReader { geo in
			ZStack {
				Color.ypWhite.ignoresSafeArea()
				
				ScrollView(.vertical) {
					VStack(spacing: .zero) {
						CoverImageView(
							urlString: catalog.coverImageURLString,
							height: geo.size.width * coverImageWidthHeightRatio
						)
						
						AboutCollectionView(
							catalog: catalog,
							performAuthorSite: performAuthorSite
						)
						
						#warning("TODO: fix")
//						NFTCollectionView(
//							initialNFTsIDs: catalog.nftsIDs,
//							isFromCollection: true,
//							collectionID: catalog.id,
//							nftService: nftService,
//							loadCollection: loadCollection,
//							hidesToolbar: true
//						)
//						.scrollDisabled(true)
//						.safeAreaPadding(.bottom)
//						.padding(.bottom, 20)
//						.padding(.top, 24)
					}
				}
				.scrollContentBackground(.hidden)
				.scrollIndicators(.hidden)
				.ignoresSafeArea(edges: .top)
			}
			.safeAreaInset(edge: .top) {
				let height = geo.safeAreaInsets.top - 16
				let limitedHeight = height.isFinite && height > 0 ? height : 0
				
				CustomBackButton(
					limitedHeight: limitedHeight,
					backAction: backAction
				)
			}
		}
	}
}

// MARK: - Subviews
fileprivate struct CustomBackButton: View {
	let limitedHeight: CGFloat
	let backAction: () -> Void
	
	var body: some View {
		HStack {
			Button(action: backAction) {
				Image.chevronLeft
					.font(.bold22)
					.foregroundStyle(.ypBlack)
					.frame(width: 44, height: 44)
					.background(
						Circle()
							.fill(.ultraThinMaterial)
							.strokeBorder(.regularMaterial, lineWidth: 0.5)
					)
			}
			Spacer()
		}
		.background(
			Rectangle()
				.fill(.ypWhite)
				.blur(radius: 50, opaque: false)
				.frame(width: limitedHeight * 20, height: limitedHeight * 4)
				.offset(y: -limitedHeight * 2)
				.ignoresSafeArea()
		)
		.frame(height: limitedHeight)
		.padding(.leading, 8)
	}
}


fileprivate struct AboutCollectionView: View {
	let catalog: CatalogCollectionItemResponse
	let performAuthorSite: (String) -> Void
	
	var body: some View {
		VStack(spacing: .zero) {
			Text(catalog.name)
				.foregroundStyle(.ypBlack)
				.font(.bold22)
				.frame(maxWidth: .infinity, alignment: .leading)
			
			HStack {
                Text(.createdBy)
					.foregroundStyle(.ypBlack)
					.font(.regular13)
				
				Button {
					// MARK: - не грузится? - норм! - с апи призодят битые url
                     performAuthorSite(catalog.websiteURLString)
				} label: {
					Text(catalog.authorName)
						.foregroundStyle(.ypBlueUniversal)
						.font(.regular15)
				}
				.buttonStyle(.plain)
				.contentShape(Rectangle())
			}
			.padding(.top, 8)
			.frame(maxWidth: .infinity, alignment: .leading)
			
			Text(catalog.description)
				.foregroundStyle(.ypBlack)
				.font(.regular13)
				.frame(maxWidth: .infinity, alignment: .leading)
				.padding(.top, 4)
		}
		.padding(.top, 16)
		.padding(.horizontal, 16)
	}
}

fileprivate struct CoverImageView: View {
	let urlString: String
	let height: CGFloat
	var body: some View {
		AsyncImageCached(urlString: urlString) { phase in
			switch phase {
			case .empty, .error:
				Color.ypBackgroundUniversal
					.overlay {
						ProgressView()
							.progressViewStyle(.circular)
					}
			case .loaded(let uIImage):
				Image(uiImage: uIImage)
					.resizable()
			}
		}
		.scaledToFill()
		.frame(height: height)
		.clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 0, bottomTrailingRadius: 0))
		.stretchy()
	}
}


// MARK: - Preview
#Preview {
	CatalogNFTCollectionView(
		backAction: {},
		performAuthorSite: {_ in},
		catalog: .mock1,
		service: AppContainer.debugMock.makeNFTManagerDIContainer()
	)
}



struct _NFTCollectionView: View {
	@State private var collection: [NFTModelContainer] = [
		.mock,
		.badImageURLMock,
		.mock,
		.badImageURLMock,
		.mock,
		.badImageURLMock,
		.mock,
		.badImageURLMock,
		.mock,
		.badImageURLMock,
		.mock,
		.badImageURLMock,
	]
	let didTapDetail: (NFTModelContainer) -> Void = { _ in }
	let likeAction: () -> Void = {}
	let cartAction: () -> Void = {}
	
	private let columns = Array(
		repeating: GridItem(.flexible(), spacing: 8, alignment: .top),
		count: 3
	)
	
	var body: some View {
		ScrollView(.vertical) {
			LazyVGrid(
				columns: columns,
				alignment: .center,
				spacing: 8
			) {
				ForEach(collection) { model in
					NFTVerticalCell(
						model: model,
						didTapDetail: didTapDetail,
						likeAction: likeAction,
						cartAction: cartAction
					)
				}
			}
		}
		.padding(.horizontal, 8)
		.scrollContentBackground(.hidden)
		.scrollIndicators(.hidden)
		.scrollBounceBehavior(.basedOnSize, axes: .vertical)
	}
}

#Preview {
	_NFTCollectionView()
		.background(.ypWhite)
}
