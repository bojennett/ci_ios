//
//  LightItalicCaption.swift
//  bluetoothsdk-test
//
//  Created by Joseph A. Bennett on 11/10/22.
//

import SwiftUI

struct LightItalicCaption: View {
	let text	: String
	
	var body: some View {
		Text("_\(text)_").font(.caption.weight(.light))
	}
}
