//
//  NetworkMonitor.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.01.2026.
//

import Network
import Combine
import os

nonisolated protocol NetworkMonitorProtocol: Sendable {
	@MainActor var isOnlineUI: Bool { get }
	
	var isOnline: Bool { get }
	var isWifiOnly: Bool { get }
	var isLowQuality: Bool { get }
}

final class NetworkMonitor {
	private let networkState = OSAllocatedUnfairLock(initialState: MonitorState())
	static let shared = NetworkMonitor()
	
	private let monitor = NWPathMonitor()
	private let queue = DispatchQueue(
		label: "NetworkMonitor.queue",
		qos: .utility,
		attributes: .initiallyInactive,
		autoreleaseFrequency: .never,
		target: .global(qos: .utility)
	)
	
	private init() {
		startMonitoring()
	}
	
	deinit {
		monitor.cancel()
	}
}

// MARK: - NetworkMonitor Extensions
// --- helpers ---
private extension NetworkMonitor {
	struct MonitorState: Sendable {
		var isReachable = false
		var interfaceType: InterfaceType = .unknown
		var isExpensive = false
		
		mutating func classifyInterface(_ path: NWPath) {
			let type: InterfaceType
			if path.usesInterfaceType(.wifi) { type = .wifi }
			else if path.usesInterfaceType(.cellular) { type = .cellular }
			else if path.usesInterfaceType(.wiredEthernet) { type = .wired }
			else if path.availableInterfaces.isEmpty { type = .unknown }
			else { type = .other }
			
			interfaceType = type
		}
	}
	
	enum InterfaceType {
		case wifi, cellular, wired, other, unknown
	}
	
	func startMonitoring() {
	   monitor.pathUpdateHandler = { [weak self] path in
		   guard let self else { return }
		   
		   networkState.withLock { state in
			   state.isReachable = path.status == .satisfied
			   state.isExpensive = path.isExpensive
			   state.classifyInterface(path)
			   
			   // Debug log
			   print("Network: \(state.isReachable ? "Online" : "Offline") | \(state.interfaceType) | Expensive: \(state.isExpensive)")
		   }
	   }
	   
	   queue.activate()
	   monitor.start(queue: queue)
   }
}

// --- conformance ---
extension NetworkMonitor: NetworkMonitorProtocol {
	@MainActor var isOnlineUI: Bool {
		isOnline
	}
	
	nonisolated var isOnline: Bool {
		networkState.withLock(\.isReachable)
	}
	nonisolated var isWifiOnly: Bool {
		networkState.withLock { $0.interfaceType == .wifi }
	}
	nonisolated var isLowQuality: Bool {
		networkState.withLock { $0.interfaceType == .cellular || $0.isExpensive }
	}
}
