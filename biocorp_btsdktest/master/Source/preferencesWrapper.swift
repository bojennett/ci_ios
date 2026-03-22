//
//  preferencesWrapper.swift
//  CIbtsdktest
//
//  Created by Joseph Bennett on 12/7/22.
//  Copyright © 2022 CareInnovations. All rights reserved.
//

import Foundation

class preferencesWrapper: ObservableObject {
	@Published var devices		: [ String ]
	
	internal var prefs			= Preferences()
	
	init() {
		devices	= prefs.devices
		
		refresh()
	}
	
	func refresh() {
		devices	= prefs.devices
		
		for id in devices {
			if let device = prefs.getDevice(id) {
				gblSDK?.addPairedDevice(id, attributes: device["attributes"]!, indexes: device["indexes"]!)
			}
		}
	}
}
