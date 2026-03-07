//
//  PhoneVerificationView.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 31.01.2026.
//

import SwiftUI

struct PhoneVerificationView: View {
	@Binding var value: String
	let namespace: Namespace.ID
	@FocusState var focusedField: AuthField?
	
	private let mask = "+7(___)___-__-__"
	
	var body: some View {
		ZStack {
			HStack(spacing: 2) {
				let string = mask.formatPhoneNumber(with: value)
				ForEach(0..<string.count, id: \.self) { index in
					CharacterView(string, index: index)
				}
			}
			.animation(.easeInOut(duration: 0.2), value: value)
			.padding()
			.background(
				ZStack {
					Capsule()
						.fill(.ultraThickMaterial)
						.stroke(Color.gray.opacity(0.5), lineWidth: 1)
						.matchedGeometryEffect(id: "border_single", in: namespace)
					
					ForEach(0..<6, id: \.self) { index in
						Capsule()
							.stroke(Color.gray.opacity(0.5), lineWidth: 1)
							.opacity(0)
							.matchedGeometryEffect(id: "border_\(index)", in: namespace)
					}
					.drawingGroup()
				}
			)
			.onTapGesture {
				focusedField = .phone
			}
			
			TextField(
				"Номер телефона",
				text: .init(
					get: { value },
					set: { newValue in
						let cleaned = newValue.filter {$0.isNumber && $0.isHexDigit}
						guard cleaned.count <= 10 else { return }
						value = cleaned
					}
				)
			)
			.keyboardType(.numberPad)
			.textContentType(.telephoneNumber)
			.focused($focusedField, equals: .phone)
			.opacity(0)
			.frame(width: 0, height: 0)
		}
	}
	
	private func CharacterView(_ string: String, index: Int) -> some View {
		let startIndex = string.startIndex
		let stringIndex = string.index(startIndex, offsetBy: index)
		let char = String(string[stringIndex])
		
		return Text(char)
			.font(
				["(", ")", "_", "-"].contains(char) ?
					.system(size: 20, weight: .thin, design: .rounded) :
						.system(size: 20, weight: .bold, design: .rounded)
			)
			.frame(width: 16)
	}
}
