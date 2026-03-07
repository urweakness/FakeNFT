import Foundation

enum HTTPMethod: String {
    case GET, PUT, POST, DELETE
}

enum NoSortOption: SortOptionRepresentable {
	case none
	var queryStringValue: String { "" }
}

protocol SortOptionRepresentable: Codable, Sendable, Hashable, BitwiseCopyable {
	var queryStringValue: String { get }
}

protocol NetworkRequestProtocol: Sendable {
	associatedtype SortOption: SortOptionRepresentable
	typealias noType = NoSortOption
	
	var endpoint: Endpoint { get }
    var dto: Encodable? { get }
	var sortOption: SortOption? { get }
	var config: AppConfiguration { get }
}

// default values
extension NetworkRequestProtocol {
    var dto: Encodable? { nil }
}

extension NetworkRequestProtocol where SortOption == noType {
	var sortOption: NoSortOption? { nil }
}
