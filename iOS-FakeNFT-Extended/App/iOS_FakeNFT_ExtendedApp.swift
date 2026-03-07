import SwiftUI

@main
struct iOS_FakeNFT_ExtendedApp: App {
	@Environment(\.scenePhase) private var scenePhase
	@State private var appCoordinator: AppCoordinator
	
	init() {
		#warning("TODO: PROD/MOCK APPCONTAINER")
		let appContainer = AppContainer.debugMock
		let updater = BackgroundUpdater(
			syncableContainer: appContainer.makeSyncableDIContainer()
		)
		_appCoordinator = .init(
			initialValue: .init(appContainer: appContainer, updater: updater)
		)
		
		let _ = NetworkMonitor.shared // prerun
	}
	
    var body: some Scene {
        WindowGroup {
			content
				.task {
					try? await Task.sleep(for: .seconds(0.15))
					appCoordinator.onAppear()
				}
				.overlay {
					if appCoordinator.didLaunch && scenePhase != .active {
						Rectangle()
							.fill(.bar)
							.ignoresSafeArea()
					}
				}
				.onReceive(
					NotificationCenter.default
						.publisher(for: .authStateChanged)
						.receive(on: RunLoop.main)
					,
					perform: appCoordinator.handleAuthStateChangedNotification
				)
				.animation(
					Constants.defaultAnimation,
					value: appCoordinator.state
				)
				.animation(
					.easeInOut(duration: 0.15),
					value: scenePhase
				)
        }
		.backgroundTask(
			.appRefresh(AppCoordinator.backgroundUpdatesTaskIdentifier),
			action: appCoordinator.performBackgroundUpdate
		)
		.onChange(of: scenePhase, appCoordinator.performScenePhaseUpdateHandler)
    }
	
	@ViewBuilder
	private var content: some View {
		switch appCoordinator.state {
		case .splash:
			SplashView(onComplete: appCoordinator.onSplashComplete)
				.transition(
					.push(from: .bottom)
					.animation(.easeInOut(duration: 1))
				)
		case .onboarding:
			OnboardingView(onComplete: appCoordinator.onOnboardingComplete)
				.transition(.scale(scale: 1.2).combined(with: .opacity))
		case .auth:
			AuthorizationView(
				service: appCoordinator.appContainer.makeAuthDIContainer(),
				secureStorage: appCoordinator.authSecStorage,
				onBack: appCoordinator.performOnboardingFlow,
				onComplete: appCoordinator.onAuthComplete
			)
			.transition(.scale(scale: 1.2).combined(with: .opacity))
		case .main:
			CoordinatorView(
				appContainer: appCoordinator.appContainer,
				didUpdatePath: appCoordinator.updater.didUpdatePath,
				didUpdateTab: appCoordinator.updater.didUpdateTab
			)
			.transition(.scale(scale: 1.2).combined(with: .opacity))
		}
	}
}
