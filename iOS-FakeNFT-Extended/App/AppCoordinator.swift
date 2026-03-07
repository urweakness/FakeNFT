//
//  AppCoordinator.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 10.02.2026.
//

import SwiftUI
import BackgroundTasks

@MainActor
@Observable
final class AppCoordinator {
	static let backgroundUpdatesTaskIdentifier = "com.fakeNFT.backgroundUpdates"
		
	let appContainer: AppContainer
	let updater: BackgroundUpdater
	
	init(appContainer: AppContainer, updater: BackgroundUpdater) {
		self.appContainer = appContainer
		self.updater = updater
	}
	
	private(set) var state: RootPage = .splash
	private(set) var didLaunch = false
	
	private let storage = L1Storage.shared
	let authSecStorage = AuthSecureStorage(service: Constants.userDataKeychainService)
}

// MARK: - AppCoordinator Extensions
// --- navigation ---
#warning("TODO: remove onboarding as segregated state, merge with auth")

extension AppCoordinator {
	private func checkLaunchState() {
		let isOnboardingComplete = storage.value(forKey: Constants.isOnboardingCompleteKey) ?? false
		let isAuthed = storage.value(forKey: Constants.isAuthedKey) ?? false
		
		if isAuthed {
			state = .main
		} else if isOnboardingComplete {
			state = .auth
		} else {
			state = .onboarding
		}
	}
	
	func performMainFlow() {
		state = .main
	}
	
	func performAuthFlow() {
		state = .auth
	}
	
	func performOnboardingFlow() {
		state = .onboarding
	}
	
	func onSplashComplete() {
		checkLaunchState()
	}
	
	func onAuthComplete() {
		storage.set(true, forKey: Constants.isAuthedKey)
		checkLaunchState()
	}
	
	func onAppear() {
		didLaunch = true
	}
	
	func onOnboardingComplete() {
//		storage.set(true, forKey: Constants.isOnboardingCompleteKey)
//		checkLaunchState()
		state = .auth
	}
	
	func didLogout() {
		storage.set(false, forKey: Constants.isAuthedKey)
		checkLaunchState()
	}
}

// --- helpers ---
extension AppCoordinator {
	var isAuthed: Bool {
		storage.value(forKey: Constants.isAuthedKey) ?? false
	}
	
	func handleAuthStateChangedNotification(_ notification: Notification) {
		let isAuthed = notification.userInfo?[Constants.isAuthedKey] as? Bool ?? false
		print("auth notification received with newAuthState: \(isAuthed)")
		
		defer { scheduleAppRefresh() }
		
		if isAuthed {
			updater.startLongPollingUpdates()
			performMainFlow()
		} else {
			updater.stopLongPollingUpdates()
			performAuthFlow()
		}
	}
	
	func performScenePhaseUpdateHandler(_: ScenePhase, newPhase: ScenePhase) {
		switch (newPhase, isAuthed) {
		case (.active, true):
			updater.startLongPollingUpdates()
		case (.inactive, _):
			updater.stopLongPollingUpdates()
		case (.background, _):
			scheduleAppRefresh()
			UIPasteboard.general.string = "" // for security reason
		default:
			break
		}
	}
	
	private func scheduleAppRefresh() {
		let request = BGAppRefreshTaskRequest(identifier: Self.backgroundUpdatesTaskIdentifier)
		
		request.earliestBeginDate = Date(timeIntervalSinceNow: Constants.bgTaskRefreshInterval)
		
		do {
			try BGTaskScheduler.shared.submit(request)
			print("BGTask scheduled: \(Self.backgroundUpdatesTaskIdentifier)")
		} catch {
			print("Failed to schedule BGTask: \(error.localizedDescription)")
		}
	}
	
	@Sendable
	func performBackgroundUpdate() async {
		guard isAuthed else { return }
		scheduleAppRefresh()
		await updater.performForceUpdate()
	}
}
