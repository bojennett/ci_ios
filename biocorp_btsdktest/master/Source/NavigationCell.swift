//
//  NavigationCell.swift
//  CIbtsdktest
//
//  Created by Joseph Bennett on 12/7/22.
//  Copyright © 2022 CareInnovations. All rights reserved.
//

import SwiftUI

struct NavigationCell: View {
	let text: String

	var body: some View {
		HStack {
			SemiBoldCaption(text: text).frame(maxWidth: .infinity, alignment: .topLeading)
			Image(systemName: "chevron.right").foregroundColor(Color.secondary).frame(alignment: .topTrailing)
		}
	}
}

