//
//  fora_p20b.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/14/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class foraP20B: CICommonDevice {
	internal enum state {
		case idle
		case pair_start
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_measure
		case measure_cancelled
	}

	internal var mDIS					: obs_device_information?
	internal var mBPS					: obs_blood_pressure?
	internal var mState					: state

	internal var _measurements				: [[ String : String ]]!

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return (org_bluetooth_service.blood_pressure.UUID)
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ obs_device_information.scan_service,
				 org_bluetooth_service.blood_pressure.UUID ]
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getCharacteristicUUIDsFor(_ service: String) -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		switch (service.uppercased()) {
		case org_bluetooth_service.device_information.rawValue	: uuids.append(contentsOf: obs_device_information.discover_characteristics())
		case org_bluetooth_service.blood_pressure.rawValue		: break
		default: break
		}
				
		return (uuids)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mDIS				= obs_device_information()
		mBPS				= obs_blood_pressure()
		mState				= .idle
		_measurements		= [[ String : String]]()
	}

}
