//
//  obc_measurement_interval.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/14/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_measurement_interval: ci_obc_template {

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

			var interval = 0
			if (data.count == 2) {
				interval = Int(ciUtilities.toLittleEndianUInt16(data))
			}
			else {
				interval = Int(data[0])
			}
			
			pAttributes["interval"] = String(format: "%d", interval)
			self.allConfigured?()
		}
	}

}
