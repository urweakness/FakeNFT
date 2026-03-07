//
//  OTPVerificationView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 31.01.2026.
//

import SwiftUI

struct OTPVerificationView: View {
	@Binding var value: String
	let namespace: Namespace.ID
	let typingState: TypingState
	let clearField: () -> Void
	@FocusState var focusedField: AuthField?
	
	@State private var invalidTrigger = false
	
	var body: some View {
		ZStack {
			HStack(spacing: 10) {
				ForEach(0..<6, id: \.self) { index in
					CharacterView(index: index)
				}
				.drawingGroup()
			}
			.animation(.easeInOut(duration: 0.2), value: value)
			.phaseAnimator(
				[0, -5, 5, -5, 0],
				trigger: invalidTrigger,
				content: { content, offset in
					content
						.offset(x: offset)
				},
				animation: { _ in .linear(duration: 0.05) }
			)
			.overlay(alignment: .bottom) {
				Rectangle()
					.frame(height: 2)
					.opacity(0)
					.offset(y: -16)
					.matchedGeometryEffect(id: "border_single", in: namespace)
			}
			.padding()
			.background(.ypWhite.opacity(0.01))
			.compositingGroup()
			.onChange(of: typingState) {
				if typingState == .invalid {
					invalidTrigger.toggle()
					
					Task {
						try? await Task.sleep(for: .seconds(0.05 * 8))
						clearField()
					}
				}
			}
			.onTapGesture {
				focusedField = .otp
			}
			
			TextField("", text: .init(
				get: { value },
				set: { newValue in
					let cleaned = newValue.filter(\.isNumber)
					guard cleaned.count <= 6 else { return }
					value = cleaned
				}
			))
			.keyboardType(.numberPad)
			.textContentType(.oneTimeCode)
			.focused($focusedField, equals: .otp)
			.opacity(0)
			.frame(width: 0, height: 0)
		}
	}
	
	func CharacterView(index: Int) -> some View {
		ZStack(alignment: .bottom) {
			let char = string(index)
			Group {
				if !char.isEmpty {
					Text(char)
						.transition(.blurReplace)
				} else {
					Text("0")
						.opacity(0)
				}
			}
			.font(.bold22)
			.padding(.bottom)

			Rectangle()
				.fill(
					borderColor(
						forState: typingState,
						isCurrent: index == value.count
					)
				)
				.frame(height: 1)
				.matchedGeometryEffect(id: "border_\(index)", in: namespace)
		}
		.frame(width: 40, height: 60)
	}
	
	func string(_ index: Int) -> String {
		if index < value.count {
			let startIndex = value.startIndex
			let stringIndex = value.index(startIndex, offsetBy: index)
			
			return String(value[stringIndex])
		} else {
			return ""
		}
	}
	
	func borderColor(forState state: TypingState, isCurrent: Bool) -> Color {
		switch state {
		case .none:
			.gray
		case .typing:
			isCurrent ? .ypBlack : .gray
		case .valid:
			.ypGreenUniversal
		case .invalid:
			.ypRedUniversal
		}
	}
}

