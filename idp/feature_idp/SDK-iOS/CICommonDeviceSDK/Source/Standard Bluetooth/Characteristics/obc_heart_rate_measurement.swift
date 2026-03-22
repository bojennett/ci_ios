//
//  obc_heart_rate_measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 8/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_heart_rate_measurement: ci_obc_template {

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("(\(isNotifying)) - do nothing")
	}

	//--------------------------------------------------------------------------------
	// Function Name: didUpdateValue
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			log.v ("\(ciUtilities.hexStringFrom(data))")
		}
	}

}
