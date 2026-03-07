//
//  NFTVerticalCell.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.12.2025.
//

import SwiftUI

struct NFTVerticalCell: View, @MainActor Equatable {
	
	static func == (lhs: Self, rhs: Self) -> Bool {
		lhs.model?.id == rhs.model?.id &&
		lhs.model?.isFavorite == rhs.model?.isFavorite &&
		lhs.model?.isInCart == rhs.model?.isInCart
	}
	
	let model: NFTModelContainer?
	let didTapDetail: (NFTModelContainer) -> Void
	let likeAction: () -> Void
	let cartAction: () -> Void
	let columnsCount: Int
	
	init(
		model: NFTModelContainer?,
		didTapDetail: @escaping (NFTModelContainer) -> Void,
		likeAction: @escaping () -> Void,
		cartAction: @escaping () -> Void,
		columnsCount: Int = 3
	) {
		self.model = model
		self.didTapDetail = didTapDetail
		self.likeAction = likeAction
		self.cartAction = cartAction
		self.columnsCount = columnsCount
	}
	
	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			NFTImageView(
				model: model?.nft,
				isFavourited: model?.isFavorite,
				layout: .my,
				likeAction: likeAction,
			)
			.id(model?.isFavorite)
			
			RatingPreview(rating: model?.nft.rating.toUInt8OrNil)
			
			if columnsCount <= 3 {
				HStack {
					VStack(alignment: .leading, spacing: 4) {
						nameLabel
						costLabel
					}
					Spacer()
					cartButton
				}
			}
		}
		.onTapGesture {
			guard let model else { return }
			HapticPerfromer.shared.play(.impact(.soft))
			didTapDetail(model)
		}
	}
	
	private var nameLabel: some View {
		Text(model?.nft.name ?? NFTResponse.mock.name)
			.foregroundStyle(.ypBlack)
			.lineLimit(Constants.nftNameLineLimit)
			.truncationMode(.tail)
			.font(columnsCount >= 3 ? .bold17 : .bold32)
			.applySkeleton(model)
	}
	
	private var costLabel: some View {
		Text(formatterPriceString)
			.foregroundStyle(.ypBlack)
			.font(
				columnsCount >= 3 ? .medium10 :
						.system(size: 20, weight: .medium, design: .rounded)
			)
			.applySkeleton(model)
	}
	
	private var cartButton: some View {
		Button {
			HapticPerfromer.shared.play(.impact(.light))
			cartAction()
		} label: {
			((model?.isInCart ?? false) ? Image.removeFromCart : Image.addToCart)
				.resizable()
				.font(.cartIcon)
				.foregroundStyle(.ypBlack)
				.frame(width: 40, height: 40)
		}
		.disabled(model == nil)
		.applySkeleton(model)
	}
	
	private var formatterPriceString: String {
		guard
			let price = model?.nft.price,
			let double = Double("\(price)")
		else {
			return "0,0 ETH"
		}
		
		return String(format: "%.2f", double).replacingOccurrences(of: ".", with: ",") + " ETH"
	}
}

#if DEBUG
#Preview {
	@Previewable @State var columns = Array(
		repeating: GridItem(.flexible(), spacing: 8, alignment: .top),
		count: 3
	)
	
	ScrollView(.vertical){
		LazyVGrid(
			columns: columns,
			alignment: .center,
			spacing: 28
		) {
			ForEach(0..<10) { id in
				NFTVerticalCell(
					model: [.mock, .badImageURLMock].randomElement()!,
					didTapDetail: {_ in},
					likeAction: {},
					cartAction: {},
					columnsCount: columns.count
				)
			}
		}
		.padding(.horizontal)
	}
	.scrollIndicators(.hidden)
	.scrollContentBackground(.hidden)
	.safeAreaInset(edge: .top) {
		HStack {
			Spacer()
			
			Menu("", systemImage: "rectangle.3.group.fill") {
				Button {
					withAnimation(.easeInOut(duration: 0.1)) {
						columns = Array(
							repeating: GridItem(.flexible(), spacing: 8, alignment: .top),
							count: 4
						)
					}
				} label: {
					Text("4xX")
				}
				
				Button {
					withAnimation(.easeInOut(duration: 0.1)) {
						columns = Array(
							repeating: GridItem(.flexible(), spacing: 8, alignment: .top),
							count: 3
						)
					}
				} label: {
					Text("3xX")
				}
				
				Button {
					withAnimation(.easeInOut(duration: 0.1)) {
						columns = Array(
							repeating: GridItem(.flexible(), spacing: 8, alignment: .top),
							count: 2
						)
					}
				} label: {
					Text("2xX")
				}
				
				Button {
					withAnimation(.easeInOut(duration: 0.1)) {
						columns = Array(
							repeating: GridItem(.flexible(), spacing: 8, alignment: .top),
							count: 1
						)
					}
				} label: {
					Text("1xX")
				}
			}
		}
	}
}
#endif
