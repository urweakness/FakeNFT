//
//  Stretchy.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 26.12.2025.
//

import SwiftUI

extension View {
	func stretchy() -> some View {
		visualEffect { effect, proxy in			
			let currentHeight = proxy.size.height
			let scrollOffset = proxy.frame(in: .scrollView).minY
			let positiveOffset = max(0, scrollOffset)
			
			let newHeight = currentHeight + positiveOffset
			let scaleFactor = newHeight / currentHeight
			
			return effect
				.scaleEffect(
					x: scaleFactor,
					y: scaleFactor,
					anchor: .bottom
				)
		}
	}
	
	func stretchyOffset(config: StretchyConfig) -> some View {
		visualEffect { effect, proxy in
			let data = StretchyCalculator.getStretchyData(
				proxy: proxy,
				config: config
			)
			
			guard !data.frame.isEmpty else {
				return effect
					.offset(x: 0, y: 0)
			}
			
			let visualData = StretchyCalculator.getVisualStretchyData(
				data: data,
				config: config
			)
			
			let isHorizontal = config.axis == .horizontal
			let isVertical = config.axis == .vertical
			return effect
				.offset(
					x: isHorizontal ? visualData.resultOffset : 0,
					y: isVertical ? -visualData.resultOffset : 0
				)
		}
	}
	
	func stretchyScale(config: StretchyConfig) -> some View {
		visualEffect { effect, proxy in
			let data = StretchyCalculator.getStretchyData(
				proxy: proxy,
				config: config
			)
			
			guard !data.frame.isEmpty else {
				return effect
					.scaleEffect(x: 1, y: 1, anchor: .center)
			}
			
			let visualData = StretchyCalculator.getVisualStretchyData(
				data: data,
				config: config
			)
			
			return effect
				.scaleEffect(
					x: 1 + visualData.scaleFactor,
					y: 1 + visualData.scaleFactor,
					anchor: visualData.anchor
				)
		}
	}
}

struct StretchyConfig: Sendable {
	let size: CGSize
	let axis: Axis.Set
	let edges: Edge.Set
	
	init(
		size: CGSize,
		scrollAxis axis: Axis.Set = [.horizontal, .vertical],
		edges: Edge.Set = .all,
	) {
		self.size = size
		self.axis = axis
		self.edges = edges
	}
}

nonisolated
fileprivate struct StretchyData {
	let frame: CGRect
	let offset: CGFloat
	let initValue: CGFloat
	let compValue: CGFloat
}

nonisolated
fileprivate struct VisualStretchyData {
	let resultOffset: CGFloat
	let scaleFactor: CGFloat
	let anchor: UnitPoint
}

nonisolated
fileprivate enum StretchyCalculator {
	static func getStretchyData(proxy: GeometryProxy, config: StretchyConfig) -> StretchyData {
		let frame: CGRect
		let offset: CGFloat
		let initValue: CGFloat
		let compValue: CGFloat
		
		switch config.axis {
		case [.horizontal, .vertical]:
			frame = proxy.frame(in: .scrollView)
			offset = frame.minX
			initValue = config.size.width
			compValue = frame.width
		case .horizontal, [.horizontal]:
			frame = proxy.frame(in: .scrollView(axis: .horizontal))
			offset = frame.minX
			initValue = config.size.width
			compValue = frame.width
		case .vertical, [.vertical]:
			frame = proxy.frame(in: .scrollView(axis: .vertical))
			offset = frame.minY
			initValue = config.size.height
			compValue = frame.height
		default:
			frame = .zero
			offset = .zero
			initValue = .zero
			compValue = .zero
		}
		
		return .init(
			frame: frame,
			offset: offset,
			initValue: initValue,
			compValue: compValue
		)
	}
	
	static func getVisualStretchyData(data: StretchyData, config: StretchyConfig) -> VisualStretchyData {
		let resultOffset: CGFloat
		let isTop = [.vertical, .top].contains(config.edges)
		let isBottom = [.vertical, .bottom].contains(config.edges)
		if [.horizontal, .leading, .trailing].contains(config.edges) {
			if data.offset >= 0 {
				resultOffset = -data.offset
			} else if data.offset < -data.compValue + data.initValue {
				resultOffset = -data.offset + (-data.compValue + data.initValue)
			} else {
				resultOffset = 0
			}
		} else if [.vertical, .top, .bottom].contains(config.edges) {
			if isTop, data.offset >= 0 {
				resultOffset = data.offset
			} else if isBottom, data.offset < -data.compValue + data.initValue {
				resultOffset = abs(data.offset + data.compValue - data.initValue)
			} else {
				resultOffset = 0
			}
		} else {
			resultOffset = 0
		}

		let scaleFactor = abs(resultOffset / data.compValue)
		
		let anchor: UnitPoint
		switch config.edges {
		case .top:
			anchor = .bottom
		case .bottom:
			anchor = .top
		case .vertical:
			anchor = resultOffset > 0 ? .top : .bottom
			
		case .leading:
			anchor = .leading
		case .trailing:
			anchor = .trailing
		case .horizontal:
			anchor = resultOffset > 0 ? .leading : .trailing
		default:
			anchor = .center
		}
		
		return .init(
			resultOffset: resultOffset,
			scaleFactor: scaleFactor,
			anchor: anchor
		)
	}
}
