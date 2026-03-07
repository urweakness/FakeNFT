//
//  OnboardingView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 27.12.2025.
//

import SwiftUI

struct OnboardingView: View {
	let onComplete: () -> Void
	
	@State private var viewModel = OnboardingViewModel()
	
	var body: some View {
		GeometryReader {
			let size = $0.size
			content(viewSize: size)
		}
		.background(
			Rectangle()
				.fill(.ypWhite.gradient)
				.clipShape(RoundedRectangle(cornerRadius: 60))
				.ignoresSafeArea()
		)
		.overlay(alignment: .bottom) {
			Button(action: onComplete) {
				Text("Start")
					.font(.system(.title2, design: .rounded, weight: .regular))
					.padding(.horizontal, 8)
			}
			.nftButtonStyle(filled: true, clipped: true)
			.padding(.horizontal)
		}
	}
}

struct LoopChain: Shape {
	func path(in rect: CGRect) -> Path {
		Path { path in
			let width = rect.width
			let height = rect.height
			
			path.move(to: CGPoint(x: 0, y: height))
			path.addQuadCurve(
				to: CGPoint(x: width * 0.67, y: height * 0.6),
				control: CGPoint(x: width * 0.6, y: height)
			)
		
			path.addCurve(
				to: CGPoint(x: width * 0.33, y: height * 0.6),
				control1: CGPoint(x: width * 0.75, y: height * 0.14),
				control2: CGPoint(x: width * 0.25, y: height * 0.14)
			)
			
			path.addQuadCurve(
				to: CGPoint(x: width, y: height),
				control: CGPoint(x: width * 0.4, y: height)
			)
		}
	}
}


// MARK: - OnboardingView Extensions
// --- content ---
private extension OnboardingView {
	func content(viewSize size: CGSize) -> some View {
		ScrollView(.horizontal) {
			HStack(spacing: 0) {
				ForEach(OnboardingSelection.allCases) { selection in
					Color.clear.frame(width: size.width)
				}
			}
			.scrollTargetLayout()
			.frame(height: size.height, alignment: .bottom)
			.padding(.bottom, 50)
		}
		.overlay(alignment: .top) {
			VStack {
				MorphingSymbolView(
					radius: $viewModel.radius,
					symbol: viewModel.page.symbolName,
					isSymbol: viewModel.page.isSymbol,
					progress: viewModel.progress,
					config: .init(
						font: .system(size: 180, weight: .heavy, design: .rounded),
						size: .init(width: size.width, height: size.height * 0.4),
						radius: 25,
						foregroundColor: .ypBlack
					)
				)
				.background(
					LoopChain()
						.stroke(
							.ypBlack,
							style: StrokeStyle(
								lineWidth: 5,
								lineCap: .round,
								lineJoin: .round,
								dash: [12, 8],
								dashPhase: viewModel.offset * 0.1 + (viewModel.radius) * 10 * (viewModel.chainShown ? 1 : 0)
							)
						)
				)
				
				PageContent(for: viewModel.page, viewWidth: size.width)
				
				OnboardingIndicatorsView(offset: viewModel.offset, screenWidth: size.width)
			}
		}
		.scrollTargetBehavior(.paging)
		.scrollIndicators(.hidden)
		.scrollContentBackground(.hidden)
		.scrollBounceBehavior(.basedOnSize, axes: .horizontal)
		.onScrollPhaseChange { viewModel.scrollPhaseDidChange($1, size.width) }
		.onScrollGeometryChange(
			for: CGFloat.self,
			of: { $0.contentOffset.x },
			action: { viewModel.onScrollGeometryChange($0, $1, size.width) }
		)
	}
	
	@ViewBuilder
	func PageContent(for page: OnboardingSelection, viewWidth width: CGFloat) -> some View {
		VStack(spacing: 16) {
			Text(page.title)
				.font(.system(.largeTitle, design: .rounded, weight: .thin))
			Text(viewModel.parsePageBody(page.body))
				.lineSpacing(8)
		}
		.contentTransition(.numericText(countsDown: false))
		.animation(Constants.defaultAnimation, value: viewModel.page)
		.padding(.horizontal, width * 0.1)
		.frame(width: width, height: width * 0.4)
		.multilineTextAlignment(.center)
		.allowsHitTesting(false)
	}
}

fileprivate struct Content {
	@Namespace var ns
}

#if DEBUG
#Preview {
	@Previewable @State var path: [RootPage] = []
	let content = Content()
	let container = AppContainer.debugMock
	
	NavigationStack(path: $path) {
		OnboardingView(onComplete: { path.append(.auth) })
			.navigationTransition(
				ZoomNavigationTransition
					.zoom(sourceID: RootPage.onboarding, in: content.ns)
			)
			.navigationDestination(for: RootPage.self) { page in
				switch page {
				case .auth:
					AuthorizationView(
						service: container.makeAuthDIContainer(),
						secureStorage: AuthSecureStorage(service: Constants.userDataKeychainService),
						onBack: { let _ = path.popLast() },
						onComplete: { path.append(.main) }
					)
					.navigationTransition(
						ZoomNavigationTransition
							.zoom(sourceID: RootPage.auth, in: content.ns)
					)
					.navigationBarBackButtonHidden(true)
				case .main:
					ZStack {
						Color.ypBackgroundUniversal
							.ignoresSafeArea()
						
						Text("Main View")
					}
					.navigationTransition(
						ZoomNavigationTransition
							.zoom(sourceID: RootPage.auth, in: content.ns)
					)
					.navigationBarBackButtonHidden(true)
				default:
					EmptyView()
						.navigationTransition(
							ZoomNavigationTransition
								.zoom(sourceID: RootPage.auth, in: content.ns)
						)
						.navigationBarBackButtonHidden(true)
				}
			}
	}
}
#endif
