//
//  RouteBuilder.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import Swifter
import Foundation

enum RouteBuilder {
	struct Route {
		let path: String
		let handler: (HttpRequest) -> HttpResponse
	}
	
	static func build(
		endpoint: Endpoint,
		baseHandler: @escaping (HttpRequest, String?) -> HttpResponse,
		dependencies: RouteBuilderDelegate,
		config: AppConfiguration
	) -> Route {
		let fullPath = cleanPath(endpoint.path)
		
		let usersStore = dependencies.getUsersStore()
		let jwt = dependencies.getJWTManager()
		
		let validationManager = ServerValidationManager(
			config: config,
			jwt: jwt,
			user: usersStore.findUserByAccessToken,
			updateUser: usersStore.update
		)
		let handlerManager = HandlerManager(
			handler: baseHandler,
			validationManager: validationManager
		)
		let handler = handlerManager.makeHandler(for: endpoint)
		
		return .init(path: fullPath, handler: handler)
	}
	
	private static func cleanPath(_ path: String) -> String {
		let clean = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
		let fullPath = "/\(RequestConstants.version)/\(clean)"
		
		return fullPath
	}
}
