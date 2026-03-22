//
//  ml800OTAService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/24/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class ml800OTAService: ci_obs_template {
	
	internal var mFA10Configured	: Bool = false
	internal var mFA11Configured	: Bool = false
	internal var mFA12Configured	: Bool = false

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal struct uuid {
		static let service			= CBUUID(string: "FEBA")
		static let characteristics	= [
			CBUUID(string: "FA10"),
			CBUUID(string: "FA11"),
			CBUUID(string: "FA12"),
		]
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID {
		return uuid.service
	}
	
	override class func discover_characteristics() -> [ CBUUID ] {
		return (uuid.characteristics)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		for thisCharacteristic in uuid.characteristics {
			if (thisCharacteristic == characteristic.uuid) { return true }
		}
		return (false)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		return (mFA10Configured && mFA11Configured && mFA12Configured)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Just discovering them all is enough.  We will not do OTA with this app
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case uuid.characteristics[0]: mFA10Configured = true
		case uuid.characteristics[1]: mFA11Configured = true
		case uuid.characteristics[2]: mFA12Configured = true
		default:
			log.e ("Unknown: \(characteristic.prettyID())")
		}

		if (isConfigured()) { self.allConfigured?() }		
	}
}
