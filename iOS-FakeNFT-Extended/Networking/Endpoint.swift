//
//  Endpoint.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 12.01.2026.
//


enum Endpoint: CaseIterable {
	// --- catalog collections ---
	case getCollectionsIDsDebug
	case getCollectionsIDsProd
	case getCollectionDebug
	case getCollectionProd
	
	// --- nft ---
	case getNFTDebug
	case getNFTProd
	case getFavoritesIDsDebug
	case getFavoritesIDsProd
	case addFavoriteIDDebug
	case addFavoriteIDProd
	case removeFavoriteIDDebug
	case removeFavoriteIDProd
	case getPurchasedIDsDebug
	case getPurchasedIDsProd
	
	// --- payment methods ---
	case getCurrenciesDebug
	case getCurrenciesProd
	case getCurrencyDebug
	case getCurrencyProd
	
	// --- payment ---
	case setPaymentCurrencyDebug
	case setPaymentCurrencyProd
	case tokenizeDebug
	case tokenizeProd
	case payDebug
	case payProd
	
	// --- order ---
	case getCartDebug
	case getCartProd
	case addOrderNFTIDDebug
	case addOrderNFTIDProd
	case removeOrderNFTIDDebug
	case removeOrderNFTIDProd
	
	// --- profile ---
	case getProfileDebug
	case getProfileProd
	case updateProfileDebug
	case updateProfileProd
	
	// --- users ---
	case getUsersDebug
	case getUsersProd
	case getUserDebug
	case getUserProd
	
	// --- auth ---
	case authorizeDebug
	case authorizeProd
	case submitOTPDebug
	case submitOTPProd
	case logoutDebug
	case logoutProd
}

extension Endpoint {
	var needsProtection: Bool {
		switch self {
		case .authorizeDebug, .authorizeProd, .submitOTPDebug, .submitOTPProd:
			false
		default:
			true
		}
	}
	
	var httpMethod: HTTPMethod {
		switch self {
		case .getCollectionDebug, .getCollectionProd, .getCollectionsIDsDebug, .getCollectionsIDsProd,
			 .getNFTDebug, .getNFTProd,
			 .getFavoritesIDsDebug, .getFavoritesIDsProd, .getPurchasedIDsDebug, .getPurchasedIDsProd,
			 .getCurrenciesDebug, .getCurrenciesProd, .getCurrencyDebug, .getCurrencyProd,
			 .getCartDebug, .getCartProd,
			 .getProfileDebug, .getProfileProd,
			 .getUsersDebug, .getUsersProd, .getUserDebug, .getUserProd:
			return .GET
		case .setPaymentCurrencyDebug, .setPaymentCurrencyProd, .payDebug, .payProd,
			 .updateProfileDebug, .updateProfileProd,
			 .tokenizeDebug, .tokenizeProd,
			 .addFavoriteIDDebug, .addFavoriteIDProd, .addOrderNFTIDDebug, .addOrderNFTIDProd,
			 .authorizeDebug, .authorizeProd, .submitOTPDebug, .submitOTPProd, .logoutDebug, .logoutProd:
			return .POST
		case .removeFavoriteIDDebug, .removeFavoriteIDProd, .removeOrderNFTIDDebug, .removeOrderNFTIDProd:
			return .DELETE
		}
	}
	
	var path: String {
		switch self {
		case .getCollectionsIDsDebug:
			"collectionsIDs/debug"
		case .getCollectionsIDsProd:
			"collectionsIDs/prod"
			
		case .getCollectionDebug:
			"collections/debug"
		case .getCollectionProd:
			"collections/prod"
			
		case .getNFTDebug:
			"nfts/debug"
		case .getNFTProd:
			"nfts/prod"
			
		case .getFavoritesIDsDebug, .addFavoriteIDDebug, .removeFavoriteIDDebug:
			"nfts/favoritesIDs/debug"
		case .getFavoritesIDsProd, .addFavoriteIDProd, .removeFavoriteIDProd:
			"nfts/favoritesIDs/prod"
			
		case .getPurchasedIDsDebug:
			"nfts/purchasedIDs/debug"
		case .getPurchasedIDsProd:
			"nfts/purchasedIDs/prod"
			
		case .getCurrenciesDebug:
			"currenciesIDs/debug"
		case .getCurrenciesProd:
			"currenciesIDs/prod"
			
		case .getCurrencyDebug:
			"currencies/debug"
		case .getCurrencyProd:
			"currencies/prod"
			
		case .setPaymentCurrencyDebug:
			"order/payment/currency/debug"
		case .setPaymentCurrencyProd:
			"order/payment/currency/prod"
			
		case .getCartDebug, .addOrderNFTIDDebug, .removeOrderNFTIDDebug:
			"order/debug"
		case .getCartProd, .addOrderNFTIDProd, .removeOrderNFTIDProd:
			"order/prod"
			
		case .tokenizeDebug:
			"tokenize/debug"
		case .tokenizeProd:
			"tokenize/prod"
			
		case .payDebug:
			"order/pay/debug"
		case .payProd:
			"order/pay/prod"
			
		case .getProfileDebug, .updateProfileDebug:
			"profile/debug"
		case .getProfileProd, .updateProfileProd:
			"profile/prod"
			
		case .getUsersDebug:
			"usersIDs/debug"
		case .getUsersProd:
			"usersIDs/prod"
			
		case .getUserDebug:
			"users/debug"
		case .getUserProd:
			"users/prod"
			
		case .authorizeDebug:
			"authorize/debug"
		case .authorizeProd:
			"authorize/prod"
			
		case .submitOTPDebug:
			"submitOTP/debug"
		case .submitOTPProd:
			"submitOTP/prod"
			
		case .logoutDebug:
			"logout/debug"
		case .logoutProd:
			"logout/prod"
		}
	}
}
