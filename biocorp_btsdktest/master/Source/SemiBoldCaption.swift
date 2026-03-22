//
//  SemiBoldCaption.swift
//  bluetoothsdk-test
//
//  Created by Joseph A. Bennett on 11/10/22.
//

import SwiftUI

struct SemiBoldCaption: View {
	let text	: String
	
	var body: some View {
		Text(text).font(.caption.weight(.semibold))
    }
}
