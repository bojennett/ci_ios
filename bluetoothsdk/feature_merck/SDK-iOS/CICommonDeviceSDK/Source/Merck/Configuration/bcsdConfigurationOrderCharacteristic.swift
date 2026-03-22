//
//  bcsdConfigurationOrderCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/7/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class bcsdConfigurationOrderCharacteristic: bcsd_char_template {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E391") }

	//--------------------------------------------------------------------------------
	// Function Name: didDiscover
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)

		self.mConfigured = true
	}
}
