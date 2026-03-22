//
//  obc_body_composition_measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 11/11/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class obc_body_composition_measurement: ci_obc_template {

	override class var uuid		: CBUUID { return org_bluetooth_characteristic.body_composition_measurement.UUID }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("(\(isNotifying)) - do nothing")
		mConfigured = true
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ value: Data) {
		log.v ("\(value)")
	}

}
