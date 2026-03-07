//
//  LRUImageCache.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.01.2026.
//

import UIKit
import os

fileprivate final class LRUNode: Sendable {
	let key: String
	nonisolated(unsafe) weak var prev: LRUNode?
	nonisolated(unsafe) var next: LRUNode?
	
	init(key: String) { self.key = key }
}

fileprivate struct LRUState: Sendable {
	private var head: LRUNode?
	private var tail: LRUNode?
	private var nodes = [String: LRUNode]()
	
	var count: Int { nodes.count }

	mutating func access(_ key: String) {
		if let node = nodes[key] {
			moveToTail(node)
		} else {
			let newNode = LRUNode(key: key)
			nodes[key] = newNode
			pushTail(newNode)
		}
	}

	mutating func removeOldest() -> String? {
		guard let oldest = head else { return nil }
		let key = oldest.key
		nodes.removeValue(forKey: key)
		head = oldest.next
		head?.prev = nil
		if head == nil { tail = nil }
		return key
	}

	private mutating func pushTail(_ node: LRUNode) {
		if let currentTail = tail {
			currentTail.next = node
			node.prev = currentTail
			tail = node
		} else {
			head = node
			tail = node
		}
	}

	private mutating func moveToTail(_ node: LRUNode) {
		guard node !== tail else { return }
		
		let p = node.prev
		let n = node.next
		p?.next = n
		n?.prev = p
		if node === head { head = n }
		
		pushTail(node)
	}
}

final class LRUImageCache: @unchecked Sendable {
	private var cache = NSCache<NSString, UIImage>()
	private var state: OSAllocatedUnfairLock<LRUState>
	private let maxCount: Int
	
	init(maxCount: Int = Constants.imageCacheCountLimit) {
		self.maxCount = maxCount
		
		self.state = OSAllocatedUnfairLock(initialState: LRUState())
		
		cache.countLimit = maxCount * 2 // buffer
		cache.totalCostLimit = Constants.imageCacheTotalCostLimit
	}
	
	func set(_ image: UIImage, forKey key: String) {
		cache.setObject(image, forKey: NSString(string: key))
		
		state.withLock { lru in
			lru.access(key)
			
			while lru.count > maxCount {
				if let oldestKey = lru.removeOldest() {
					cache.removeObject(forKey: NSString(string: oldestKey))
				} else { break }
			}
		}
	}
	
	func image(forKey key: String) -> UIImage? {
		guard let image = cache.object(forKey: NSString(string: key)) else {
			return nil
		}
		
		state.withLock { lru in
			lru.access(key)
		}
		
		return image
	}
	
	func removeOldest(_ count: Int = Constants.imageCacheOnMemoryWarningOldestCountRemoval) {
		state.withLock { lru in
			for _ in 0..<count {
				if let oldestKey = lru.removeOldest() {
					cache.removeObject(forKey: NSString(string: oldestKey))
				} else { break }
			}
		}
	}
}
