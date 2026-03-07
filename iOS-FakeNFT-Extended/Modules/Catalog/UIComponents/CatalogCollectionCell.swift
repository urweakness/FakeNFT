//
//  NFTCollectionCell.swift
//  iOS-FakeNFT-Extended
//
//  Created by Nikita Khon on 22.12.2025.
//

import SwiftUI

struct CatalogCollectionCell: View {
    let model: CatalogCollectionItemResponse?
    
    var body: some View {
		Group {
			if let urlString = model?.coverImageURLString {
				AsyncImageCached(urlString: urlString) { phase in
					Color.ypBackgroundUniversal
						.overlay {
							switch phase {
							case .empty, .error:
								ProgressView()
									.progressViewStyle(.circular)
							case .loaded(let uIImage):
								Image(uiImage: uIImage)
									.resizable()
									.scaledToFill()
							}
						}
				}
			} else {
				Rectangle()
					.fill(.ypBackgroundUniversal)
			}
		}
		.applySkeleton(model)
		.overlay(alignment: .bottom) {
			Rectangle()
				.fill(
					LinearGradient(
						colors: [.ypWhite.opacity(0.8), .clear],
						startPoint: .bottom,
						endPoint: .top
					)
				)
		}
		.clipShape(RoundedRectangle(cornerRadius: 32))
		.shadow(color: .ypLightGrey.opacity(0.3), radius: 7)
		.overlay(alignment: .bottomLeading) {
			Text("\(model?.name ?? "NAME") (\(Set(model?.nftsIDs ?? []).count))")
				.foregroundStyle(.ypBlack)
				.font(.bold17)
				.frame(maxWidth: .infinity, alignment: .leading)
				.applySkeleton(model)
				.clipShape(.capsule)
				.padding(.horizontal)
				.padding(.bottom, 12)
		}
		.animation(nil, value: model)
        .padding(.horizontal, 16)
		.frame(height: 80)
    }
}

extension CatalogCollectionCell: @MainActor Equatable {
	static func == (lhs: Self, rhs: Self) -> Bool {
		lhs.model?.id == rhs.model?.id
	}
}

#if DEBUG
#Preview {
	@Previewable @State var isMock = true
	
	Color.ypWhite.ignoresSafeArea()
		.overlay {
			CatalogCollectionCell(model: .mock1)
		}
}
#endif
