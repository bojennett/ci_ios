//
//  waSureBP.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/19/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class waSureBP: waCommonDevice {	
	internal var _batteryStatusChar		: waBatteryStatusCharacteristic!
	internal var _bpMeasurementChar		: waBloodPressureMeasurementCharacteristic!
	internal var _xferAppToDeviceChar	: waXferAppToDeviceCharacteristic!
	internal var _xferDeviceToAppChar	: waXferDeviceToAppCharacteristic!
	internal var _measurements			: [[ String : String ]]!
	
	//--------------------------------------------------------------------------------
	//
	// Private structure of all the UUIDs this device implements
	//
	//--------------------------------------------------------------------------------
	fileprivate struct main_uuid {
		static let service			= waCommonDevice.serviceUUID.sureBP
		static let characteristics	= [
			waCommonDevice.characteristicUUID.bpMeasurement,
			waCommonDevice.characteristicUUID.batteryStatus,
			waCommonDevice.characteristicUUID.xferAppToDevice,
			waCommonDevice.characteristicUUID.xferDeviceToApp
		]
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return CBUUID(string: main_uuid.service.rawValue)
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ obs_device_information.scan_service, CBUUID(string: main_uuid.service.rawValue) ]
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
		
		if let serviceUUID = waCommonDevice.serviceUUID(rawValue: service.uppercased()) {
			switch (serviceUUID) {
			case .sureBP:
				for thisCharacteristic in main_uuid.characteristics {
					uuids.append(CBUUID(string: thisCharacteristic.rawValue))
				}
			default: break
			}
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
		super.init()
		mService				= waCommonService(.bpcuff_welchallyn_surebp)
	}
}
