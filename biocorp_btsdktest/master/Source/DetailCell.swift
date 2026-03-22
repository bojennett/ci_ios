//
//  RightDetailView.swift
//  bluetoothsdk-test
//
//  Created by Joseph A. Bennett on 8/4/22.
//

import Foundation
import SwiftUI

struct DetailCell: View {
	let text: String
	let detail: String
		
	var body: some View {
		if ((text.count > 20) || (detail.count > 20)) {
			VStack {
				SemiBoldCaption(text: text).frame(maxWidth: .infinity, alignment: .topLeading)
				LightItalicCaption(text: detail).frame(maxWidth: .infinity, alignment: .topTrailing)
			}
		}
		else {
			HStack {
				SemiBoldCaption(text: text).frame(maxWidth: .infinity, alignment: .topLeading)
				LightItalicCaption(text: detail).frame(alignment: .topTrailing)
			}
		}
	}
}
