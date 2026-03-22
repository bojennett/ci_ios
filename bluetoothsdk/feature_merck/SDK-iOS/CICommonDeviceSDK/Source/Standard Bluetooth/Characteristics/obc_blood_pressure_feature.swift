//
//  obc_blood_pressure_feature.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_blood_pressure_feature: ci_obc_template {
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		// do nothing
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			log.v("Data = \(data.hexString)")

			let value					= (UInt16(data[1]) << 8) | (UInt16(data[0]))
			let body_movement_flag		= Bool((value & 0x0001) != 0)
			let cuff_fit_flag			= Bool((value & 0x0002) != 0)
			let irregular_pulse_flag	= Bool((value & 0x0004) != 0)
			let rate_range_flag			= Bool((value & 0x0008) != 0)
			let position_flag			= Bool((value & 0x0010) != 0)
			let multiple_bond_flag		= Bool((value & 0x0020) != 0)
			
			if (body_movement_flag   == true) { pAttributes["body_movement"]		= "true" }
			if (cuff_fit_flag        == true) { pAttributes["cuff_fit"]				= "true" }
			if (irregular_pulse_flag == true) { pAttributes["irregular_pulse"]		= "true" }
			if (rate_range_flag      == true) { pAttributes["pulse_range"]			= "true" }
			if (position_flag        == true) { pAttributes["improper_position"]	= "true" }
			if (multiple_bond_flag   == true) { pAttributes["multiple_bonding"]		= "true" }
			
			mConfigured = true
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
	}
}
