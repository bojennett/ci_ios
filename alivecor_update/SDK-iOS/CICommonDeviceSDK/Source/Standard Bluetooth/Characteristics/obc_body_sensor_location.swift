//
//  obc_body_sensor_location.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 8/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_body_sensor_location: ci_obc_template {
	
	class func locationTitle(_ value: UInt8) -> String {
		switch (value) {
		case 0x00: return ("Other")
		case 0x01: return ("Chest")
		case 0x02: return ("Wrist")
		case 0x03: return ("Finger")
		case 0x04: return ("Hand")
		case 0x05: return ("Ear Lobe")
		case 0x06: return ("Foot")
		default: return (String(format: "Unknown 0x%02X", value))
		}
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
			mConfigured	= true
			
			pAttributes["type"] = obc_body_sensor_location.locationTitle(data[0])
		}
	}

}
