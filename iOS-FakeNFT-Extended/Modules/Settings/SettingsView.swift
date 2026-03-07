//
//  SettingsView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 01.02.2026.
//

import SwiftUI

enum DeepLink: String, Hashable {
	case profile
	case favorites
	case owned
	case devices
	case notificationsAndSounds
	case confidentiality
	case dataAndMemory
	case appearance
	case energyEfficiency
	case language
	case premium
	case help
	case FAQ
	case features
}

fileprivate let rowSections: [SectionContainer] = [
	SectionContainer(contents:
		[
			SectionContent(
				title: "Мой профиль",
				imageName: "person.crop.circle",
				color: .blue,
				deepLink: .profile
			)
		]
	),
	SectionContainer(contents:
		[
			SectionContent(
				title: "Избранное",
				imageName: "heart.circle",
				color: .blue,
				deepLink: .favorites,
				detail: "20"
			),
			SectionContent(
				title: "Купленное",
				imageName: "airpods.chargingcase",
				color: .blue,
				deepLink: .owned,
				detail: "9"
			),
			SectionContent(
				title: "Устройства",
				imageName: "macbook.and.iphone",
				color: .orange,
				deepLink: .devices,
				detail: "5"
			),
		]
	),
	SectionContainer(contents:
		[
			SectionContent(
				title: "Уведомления и звуки",
				imageName: "bell.badge.fill",
				color: .ypRedUniversal,
				deepLink: .notificationsAndSounds
			),
			SectionContent(
				title: "Конфиденциальность",
				imageName: "lock.shield",
				color: .ypBlack,
				deepLink: .confidentiality
			),
			SectionContent(
				title: "Данные и память",
				imageName: "square.stack.3d.up.badge.automatic",
				color: .ypGreenUniversal,
				deepLink: .dataAndMemory
			),
			SectionContent(
				title: "Оформление",
				imageName: "circle.righthalf.filled.inverse",
				color: .cyan,
				deepLink: .appearance
			),
			SectionContent(
				title: "Энергосбережение",
				imageName: "battery.25percent",
				color: .orange,
				deepLink: .energyEfficiency,
				detail: "Выкл.",
			),
			SectionContent(
				title: "Язык",
				imageName: "globe",
				color: .purple,
				deepLink: .language,
				detail: "Русский"
			),
		]
	),
	SectionContainer(contents:
		[
			SectionContent(
				title: "FakeNFT Premium",
				imageName: "star.hexagon",
				color: .purple,
				deepLink: .premium
			)
		]
	),
	SectionContainer(contents:
		[
			SectionContent(
				title: "Помощь",
				imageName: "questionmark.bubble.fill",
				color: .orange,
				deepLink: .help
			),
			SectionContent(
				title: "Вопросы о FakeNFT",
				imageName: "questionmark.circle.fill",
				color: .indigo,
				deepLink: .FAQ
			),
			SectionContent(
				title: "Возможности FakeNFT",
				imageName: "lightbulb.circle",
				color: .ypYellowUniversal,
				deepLink: .features
			)
		]
	)
]

struct SettingsView: View {
	
	init(
		service: SettingsDIContainerProtocol,
		deepLinkHandler: @MainActor @Sendable @escaping (DeepLink) -> Void
	) {
		self.deepLinkHandler = deepLinkHandler
	}
	
	private let deepLinkHandler: @MainActor @Sendable (DeepLink) -> Void
	@State private var sections = rowSections
	@State private var offset = CGFloat.zero
	@State private var velocity = CGFloat.zero
	
	@State private var currentImageURLString: String?
	@State private var fullScreenImageDismissProgress: CGFloat = 1
	@State private var imageDetailState: ImageDetailState = .small
	@State private var isScrollDisabled = false
	@State private var headerPinned = false
	
	@Namespace private var imageNamespace
	
	private let imageDetailThreshold: CGFloat = -40
	private let username = "urweakness"
	
	private let imagesURLsStrings = [
		"https://www.hackingwithswift.com/img/covers-flat/testing@2x.png",
		"https://www.hackingwithswift.com/img/covers-flat/vapor@2x.png",
		"https://www.hackingwithswift.com/img/covers-flat/pro-swiftui@2x.png",
		"https://www.hackingwithswift.com/img/covers-flat/swift-ai-playbook@2x.png",
		"https://www.hackingwithswift.com/img/covers-flat/pro-swift@2x.png"
	]
	
	var body: some View {
		GeometryReader { geo in
			if case .full = imageDetailState {
				FullScreenImageView(
					imageState: $imageDetailState,
					fullScreenImageDismissProgress: $fullScreenImageDismissProgress,
					currentImageURLString: $currentImageURLString,
					imagesURLsStrings: imagesURLsStrings,
					size: geo.size,
					safeAreaTopHeight: geo.safeAreaInsets.top,
					safeAreaBottomHeight: geo.safeAreaInsets.bottom,
					username: username,
					namespace: imageNamespace
				)
			}
			
			ScrollView(.vertical) {
				VStack {
					SettingsProfileImageDetailView(
						state: imageDetailState,
						geo: geo,
						headerOffset: headerPinned ? offset - geo.safeAreaInsets.top : 0,
						dissapearProgress: dissapearProgress(for: geo),
						namespace: imageNamespace,
						currentImageURLString: $currentImageURLString,
						imagesURLsStrings: imagesURLsStrings,
						username: username,
						phoneNumber: "+7 960 384 9777",
						tag: "@emptine666"
					)
					.animation(
						Constants.defaultAnimation,
						value: imageDetailState
					)
					
					SettingsSectionsContentView(
						data: sections,
						handler: deepLinkHandler
					)
					Spacer()
				}
			}
			.backgroundMetaball(
				safeArea: geo.safeAreaInsets,
				progress: dissapearProgress(for: geo)
			)
			.background(alignment: .top) {
				SettingsProfileImageDetailBackgroundView(radius: geo.size.width)
					.opacity((headerPinned ? offset - geo.safeAreaInsets.top : 0) == 0 ? 1 : 0)
					.frame(
						height: geo.size.height * imageDetailState.heightRatio
					)
					.ignoresSafeArea(.container, edges: .top)
					.offset(y: -offset)
			}
			.ignoresSafeArea(.container, edges: .top)
			.onScrollGeometryChange(
				for: CGFloat.self,
				of: { $0.contentOffset.y },
				action: {
					velocity = $1 - $0
					offset = $1
				}
			)
			.onScrollPhaseChange(onScrollPhaseChange)
			.scrollDisabled(isScrollDisabled)
			.scrollIndicators(.hidden)
			.contentMargins(.bottom, 16, for: .scrollContent)
			.scrollClipDisabled(false)
			.onChange(of: offset) {
				offsetChanged(value: $1, safeAreaTopHeight: geo.safeAreaInsets.top)
			}
			.opacity(fullScreenImageDismissProgress)
		}
		.background(Color.ypWhite.ignoresSafeArea())
		.safeAreaInset(edge: .top) {
			SettingsNavigationToolbarView(
				headerPinned: headerPinned,
				username: username,
				leadingAction: leadingAction,
				trailingAction: trailingAction
			)
			.opacity(fullScreenImageDismissProgress)
		}
		.task { currentImageURLString = imagesURLsStrings.first }
	}
	
	private func leadingAction() {
		#warning("TODO: implement")
	}
	
	private func trailingAction() {
		#warning("TODO: implement")
	}
	
	private func dissapearProgress(for geo: GeometryProxy) -> CGFloat {
		offset / (imageDetailState.widthRatio * geo.size.width) * 1.5
	}
	
	private func calcHeaderPinned(safeAreaTopHeight: CGFloat) {
		let fixedTop = safeAreaTopHeight + 8
		let headerOffset = offset > fixedTop ? (offset - fixedTop) : 0
		let newState = headerOffset > 0
		if headerPinned != newState {
			headerPinned = newState
		}
	}
	
	private func onScrollPhaseChange(_: ScrollPhase, _ phase: ScrollPhase) {
		if isScrollDisabled, phase == .idle {
			isScrollDisabled = false
		}
	}
	
	private func offsetChanged(value: CGFloat, safeAreaTopHeight: CGFloat) {
		if value <= imageDetailThreshold && velocity >= -100 {
			imageDetailState = imageDetailState.next
			isScrollDisabled = true
			if imageDetailState == .full {
				withAnimation(.easeInOut(duration: 0.15)) {
					fullScreenImageDismissProgress = 0
				}
			}
			
			if imageDetailState == .small {
				currentImageURLString = imagesURLsStrings.first
			}
		}
		
		if value > 10 && imageDetailState != .small {
			imageDetailState = .small
		}
		
		calcHeaderPinned(safeAreaTopHeight: safeAreaTopHeight)
	}
}

#if DEBUG
#Preview {
	SettingsView(
		service: AppContainer.debugMock.makeSettingsDIContainer(),
		deepLinkHandler: { _ in }
	)
}
#endif

struct AnchorKey: @MainActor PreferenceKey {
	@MainActor static var defaultValue = [String : Anchor<CGRect>]()
	static func reduce(
		value: inout [String : Anchor<CGRect>],
		nextValue: () -> [String : Anchor<CGRect>]
	) {
		value.merge(nextValue()) { $1 }
	}
}

extension View {
	func backgroundMetaball(safeArea: EdgeInsets, progress: CGFloat) -> some View {
		self
			.backgroundPreferenceValue(AnchorKey.self) { pref in
				GeometryReader { proxy in
					if let anchor = pref["HEADER"] {
						let frameRect = proxy[anchor]
						let isHavingDynamicIsland = safeArea.top > 51
						let capsuleHeight = (isHavingDynamicIsland ? 36 : safeArea.top - 15)
						
						Canvas { out, size in
							out.addFilter(.alphaThreshold(min: 0.5))
							out.addFilter(.blur(radius: 12))
							
							out.drawLayer { ctx in
								if let header = ctx.resolveSymbol(id: 0) {
									ctx.draw(header, in: frameRect)
								}
								
								if let dynamicIsland = ctx.resolveSymbol(id: 1) {
									let rect = CGRect(
										x: (size.width - 120) / 2,
										y: isHavingDynamicIsland ? 13 : 0,
										width: 120,
										height: capsuleHeight
									)
									ctx.draw(dynamicIsland, in: rect)
								}
							}
						} symbols: {
							DynamicIslandCapsule(capsuleHeight)
								.tag(1)
								.id(1)
							
							HeaderView(frameRect, opacity: progress)
								.tag(0)
								.id(0)
						}
					}
				}
				.allowsHitTesting(false)
			}
	}
	
	private func HeaderView(_ frameRect: CGRect, opacity: CGFloat) -> some View {
		Circle()
			.fill(.ypBlack)
//			.scaleEffect(opacity == 0 ? 1 : max(1.05, min(opacity * 2, 1.2)))
//			.scaleEffect(max(1, opacity * 1.2))
//			.scaleEffect(max(0, min(opacity * 2, 1.2)))
	}
	
	private func DynamicIslandCapsule(_ height: CGFloat = 37) -> some View {
		RoundedRectangle(cornerRadius: 8)
			.fill(.black)
	}
}
