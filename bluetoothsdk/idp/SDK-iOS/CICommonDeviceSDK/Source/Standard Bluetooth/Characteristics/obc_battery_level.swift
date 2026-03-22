//
//  obc_battery_level.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/14/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_battery_level: ci_obc_template {
	var percentage	: Int = 0

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("Notifying: \(isNotifying)")
	}

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		log.v ("\(ciUtilities.hexStringFrom(data))")
		
		if let data = data {
			percentage		= Int(data[0])
			
			pAttributes["Percentage"] = String(format: "%d", percentage)
		}
		
		mConfigured = true
		allConfigured?()
	}

}
