//
//  SettingsProfileImageDetailImageView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

struct SettingsProfileImageDetailImageView: View {
	let state: ImageDetailState
	let dissapearProgress: CGFloat
	let size: CGSize
	let imagesURLsStrings: [String]
	@Binding var imageURLString: String?
	let namespace: Namespace.ID
	
	@State private var scrollPosition = ScrollPosition(idType: String.self)
	
	var body: some View {
		let ratio: CGFloat = 1 - dissapearProgress * 0.4
		let width: CGFloat = {
			if case .small = state {
				size.width * state.widthRatio * ratio
			} else {
				size.width * state.widthRatio
			}
		}()
		let height: CGFloat = {
			if case .small = state {
				size.width * state.widthRatio * ratio
			} else {
				size.height * state.heightRatio * ratio
			}
		}()
		
		ZStack {
			if state == .small {
				image(imagesURLsStrings.first!, id: "image_\(imagesURLsStrings.first ?? "")")
					.opacity(state == .small ? 1 : 0)
					.anchorPreference(key: AnchorKey.self, value: .bounds) { ["HEADER": $0] }
					.scaleEffect(1 + dissapearProgress * 0.1)
			} else {
				ScrollView(.horizontal) {
					HStack(spacing: 0) {
						ForEach(imagesURLsStrings, id: \.self) { string in
							image(string, id: "image_\(string)")
								.frame(
									width: width,
									height: height
								)
								.id(string)
						}
					}
					.scrollTargetLayout()
					.stretchyOffset(
						config: .init(
							size: size,
							scrollAxis: .horizontal,
							edges: .horizontal
						)
					)
				}
				.scrollClipDisabled(false)
				.scrollBounceBehavior(.basedOnSize, axes: .horizontal)
				.defaultScrollAnchor(.leading, for: .sizeChanges)
				.scrollIndicators(.hidden)
				.scrollContentBackground(.hidden)
				.scrollTargetBehavior(.paging)
				.scrollPosition($scrollPosition, anchor: .leading)
				.scrollDisabled(state == .small)
				.opacity(state != .small ? 1 : 0)
				.task {
					imageURLString = imagesURLsStrings.first
					scrollPosition.scrollTo(id: imageURLString)
				}
			}
		}
		.frame(
			width: width,
			height: height
		)
		.onChange(of: scrollPosition) {
			imageURLString = $1.viewID(type: String.self)
		}
		.opacity(1.0 - dissapearProgress * 1.1)
		.blur(radius: dissapearProgress * 8)
		.clipShape(RoundedRectangle(cornerRadius: state.cornerRadius(width: width)))
	}
	
	private func image(_ urlString: String, id: String) -> some View {
		AsyncImageCached(urlString: urlString) { phase in
			switch phase {
			case .empty:
				Color.ypBackgroundUniversal
					.overlay {
						ProgressView().progressViewStyle(.circular)
					}
			case .loaded(let uIImage):
				Image(uiImage: uIImage)
					.resizable()
			case .error:
				Color.ypBackgroundUniversal
					.overlay {
						ProgressView().progressViewStyle(.circular)
					}
			}
		}
		.matchedGeometryEffect(id: id, in: namespace)
	}
}
