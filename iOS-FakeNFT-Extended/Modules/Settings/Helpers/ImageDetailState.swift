//
//  ImageDetailState.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 02.02.2026.
//

import SwiftUI

enum ImageDetailState: Int, Equatable {
	case small, big, full
	
	var next: Self {
		if let item = Self(rawValue: rawValue + 1) {
			return item
		} else {
			return .small
		}
	}
	
	var heightRatio: CGFloat {
		if [.small, .full].contains(self) {
			0.38
		} else {
			0.7
		}
	}
	
	var widthRatio: CGFloat {
		if case .small = self {
			0.22
		} else {
			1
		}
	}
	
	var textAlignment: HorizontalAlignment {
		if case .small = self {
			.center
		} else {
			.leading
		}
	}
	
	var alignment: Alignment {
		if case .small = self {
			.bottom
		} else {
			.bottomLeading
		}
	}
	
	func cornerRadius(width: CGFloat) -> CGFloat {
		if case .small = self {
			width / 2
		} else {
			0
		}
	}
}
