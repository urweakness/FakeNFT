//
//  FullScreenImageView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 03.02.2026.
//

import SwiftUI

fileprivate enum Scroll {
	case vertical, horizontal
}

struct FullScreenImageView: View {
	@Binding var imageState: ImageDetailState
	@Binding var fullScreenImageDismissProgress: CGFloat
	@Binding var currentImageURLString: String?
	let imagesURLsStrings: [String]
	let size: CGSize
	let safeAreaTopHeight: CGFloat
	let safeAreaBottomHeight: CGFloat
	let username: String
	let namespace: Namespace.ID
	
	@State private var scrollPosition = ScrollPosition(idType: String.self)
	@State private var yOffset = CGFloat.zero
	@State private var xOffset = CGFloat.zero
	@State private var currentScroll: Scroll?
	@State private var stateChangeTask: Task<Void, Never>?
	@State private var focused = true
	
	@State private var imageScale: CGFloat = 1
	@State private var lastImageScale: CGFloat = 1
	private let maxImageScale: CGFloat = 2.5
	private let minImageScale: CGFloat = 1
	
	var body: some View {
		ZStack {
			let sign = yOffset > 0 ? 1.0 : -1.0
			ScrollView(.horizontal) {
				HStack(spacing: 0) {
					ForEach(imagesURLsStrings, id: \.self) { urlString in
						imageView(urlString)
							.opacity(currentScroll == .vertical ? 0 : 1)
							.overlay {
								if currentScroll == .vertical {
									imageView(urlString)
										.matchedGeometryEffect(
											id: "image_\(urlString)",
											in: namespace
										)
										.brightness(fullScreenImageDismissProgress * 0.4)
								}
							}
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
			.scrollIndicators(.hidden)
			.scrollContentBackground(.hidden)
			.scrollTargetBehavior(.paging)
			.scrollDisabled(currentScroll == .vertical)
			.scrollPosition($scrollPosition)
			.onScrollGeometryChange(
				for: CGFloat.self,
				of: { $0.contentOffset.x },
				action: { xOffset = $1 }
			)
			.onChange(of: scrollPosition) {
				currentImageURLString = $1.viewID(type: String.self)
			}
			.scaleEffect(imageScale)
			.offset(
				y: -safeAreaBottomHeight + size.height * 0.6 * sign * fullScreenImageDismissProgress
			)
		}
		.aspectRatio(1, contentMode: .fit)
		.frame(height: size.height)
		.offset(y: -safeAreaBottomHeight)
		.task { scrollPosition.scrollTo(id: currentImageURLString) }
		.background(.ypWhite)
		.onTapGesture {
			withAnimation(.interactiveSpring) {
				focused.toggle()
			}
		}
		.simultaneousGesture(zoomGesture)
		.simultaneousGesture(dragGesture)
		.overlay(alignment: .top, content: topToolbar)
		.overlay(alignment: .bottom, content: bottomToolbar)
	}
	
	@ViewBuilder
	private func imageView(_ urlString: String) -> some View {
		AsyncImageCached(urlString: urlString) { phase in
			switch phase {
			case .empty:
				ProgressView().progressViewStyle(.circular)
			case .loaded(let uIImage):
				Image(uiImage: uIImage)
					.resizable()
			case .error:
				ProgressView().progressViewStyle(.circular)
			}
		}
		.frame(width: size.width)
	}
	
	@ViewBuilder
	private func bottomToolbar() -> some View {
		VStack {
			FullScreenImageBottomPreview(
				strings: imagesURLsStrings,
				offset: xOffset,
				width: size.width
			)
			
			HStack {
				Button(action: {}) {
					Image(systemName: "arrowshape.turn.up.right.fill")
						.resizable()
						.scaledToFit()
						.frame(width: 20, height: 20)
				}
				
				Spacer()
				
				VStack(spacing: 0) {
					Text(username)
						.font(.subheadline)
					
					Text(Date().formatted(date: .numeric, time: .omitted))
						.font(.footnote)
				}
				.fontDesign(.rounded)
				.fontWeight(.regular)
				
				Spacer()
				
				Button(action: {}) {
					Image(systemName: "trash")
						.resizable()
						.scaledToFit()
						.frame(width: 20, height: 20)
				}
			}
		}
		.foregroundStyle(.ypBlack)
		.padding(.horizontal, 18)
		.padding(.top, 4)
		.background(.ypWhite.opacity(0.9))
		.opacity(focused ? 1 - fullScreenImageDismissProgress : 0)
		.transition(.move(edge: .bottom))
		.offset(y: focused ? 0 : safeAreaBottomHeight)
	}
	
	@ViewBuilder
	private func topToolbar() -> some View {
		HStack {
			Button(action: backAction) {
				HStack(spacing: 4) {
					Image.chevronLeft
						.font(.bold22)
					Text("Назад")
						.font(.system(.body, weight: .semibold))
				}
			}
			.frame(width: 80, alignment: .leading)
			
			Spacer()
			
			Text(
				"\((imagesURLsStrings.firstIndex(of: currentImageURLString ?? "") ?? 0) + 1) из \(imagesURLsStrings.count)"
			)
			
			Spacer()
			
			Button(action: {}) {
				Text("Изм.")
					.font(.system(.body, weight: .semibold))
			}
			.frame(width: 80, alignment: .trailing)
		}
//		.ignoresSafeArea(.container, edges: .top)
		.fontDesign(.rounded)
		.foregroundStyle(.ypBlack)
		.padding([.horizontal, .bottom], 8)
		.background(.ypWhite.opacity(0.9))
		.offset(y: -safeAreaTopHeight / 2 - (focused ? 0 : safeAreaTopHeight / 2))
		.opacity(focused ? 1 - fullScreenImageDismissProgress : 0)
		.transition(.move(edge: .top))
	}
	
	private func backAction() {
		fullScreenImageDismissProgress = 1
		imageState = .small
		currentImageURLString = imagesURLsStrings.first
	}
	
	private var zoomGesture: some Gesture {
		MagnifyGesture()
			.onChanged { value in
				let newScale = lastImageScale * value.magnification
				imageScale = newScale
			}
			.onEnded { value in
				let proposalScale = lastImageScale * value.magnification
				let resultScale = max(minImageScale, min(maxImageScale, proposalScale))
				print(proposalScale, resultScale)
				withAnimation(.interactiveSpring) {
					imageScale = resultScale
				}
				lastImageScale = imageScale
			}
	}
	
	private var dragGesture: some Gesture {
		DragGesture()
			.onChanged { value in
				let shouldHScroll = abs(value.translation.width) > abs(value.translation.height)
				
				if currentScroll == nil {
					currentScroll = shouldHScroll ? .horizontal : .vertical
				}
				
				switch currentScroll {
				case .vertical:
					yOffset = value.translation.height
					fullScreenImageDismissProgress = abs(value.translation.height) / size.height * 1.2
					
				case .horizontal:
					yOffset = 0
					fullScreenImageDismissProgress = 0
					
				default:
					break
				}
			}
			.onEnded { value in
				if currentScroll == .vertical {
					stateChangeTask?.cancel()
					stateChangeTask = Task {
						withAnimation(.easeInOut(duration: 0.15)) {
							if abs(value.translation.height) >= size.height * 0.3 || abs(value.velocity.height) >= 400 {
								fullScreenImageDismissProgress = 1
								yOffset = value.translation.height > 0 ? size.height : -size.height
								imageState = .small
							} else {
								fullScreenImageDismissProgress = 0
								yOffset = 0
							}
						}
						try? await Task.sleep(for: .seconds(0.15))
						currentScroll = nil
					}
				} else {
					currentScroll = nil
				}
			}
	}
}

struct FullScreenImageBottomPreview: View {
	let strings: [String]
	let offset: CGFloat
	let width: CGFloat
	
	var body: some View {
		ScrollView(.horizontal) {
			HStack(spacing: 0) {
				ForEach(strings, id: \.self) { string in
					AsyncImageCached(urlString: string) { phase in
						switch phase {
						case .empty:
							ProgressView().progressViewStyle(.circular)
						case .loaded(let uIImage):
							Image(uiImage: uIImage)
								.resizable()
								.scaledToFit()
						case .error:
							ProgressView().progressViewStyle(.circular)
						}
					}
					.frame(height: width * 0.12)
				}
			}
			.offset(x: width * 0.4)
			.offset(x: -offset * 0.09)
			.scrollTargetLayout()
		}
		.scrollDisabled(true)
		.scrollIndicators(.hidden)
		.scrollContentBackground(.hidden)
	}
}
