//
//  bcsdDeviceInformationService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/14/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdDeviceInformationService: bcsd_serv_template {
	
	internal var mManufacturerNameCharacteristic		: bcsdDISCharacteristic!
	internal var mModelNumberCharacteristic				: bcsdDISCharacteristic!
	internal var mSerialNumberCharacteristic			: bcsdDISCharacteristic!
	internal var mHardwareRevisionCharacteristic		: bcsdDISCharacteristic!
	internal var mFirmwareRevisionCharacteristic		: bcsdDISCharacteristic!
	internal var mSoftwareRevisionCharacteristic		: bcsdDISCharacteristic!
	internal var mHardwareSerialNumberCharacteristic	: bcsdDISCharacteristic!

	var rawDeviceInfo: bcsdRawDeviceInfo {
		var value	= bcsdRawDeviceInfo()
		value.timestamp_GL				= Int(Date().timeIntervalSince1970)
		value.manufacturer_name			= mManufacturerNameCharacteristic.value
		value.model_number				= mModelNumberCharacteristic.value
		value.serial_number				= mSerialNumberCharacteristic.value
		value.hardware_revision			= mHardwareRevisionCharacteristic.value
		value.firmware_revision			= mFirmwareRevisionCharacteristic.value
		value.software_revision			= mSoftwareRevisionCharacteristic.value
		value.hardware_serial_number	= mHardwareSerialNumberCharacteristic.value
		
		return (value)
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service					: CBUUID { return CBUUID(string: "E350") }
	
	internal enum characteristicType: String {
		case manufacturerName		= "E351"
		case modelNumber			= "E352"
		case serialNumber			= "E353"
		case hardwareRevision		= "E354"
		case firmwareRevision		= "E355"
		case softwareRevision		= "E356"
		case hardwareSerialNumber	= "E357"
		
		var uuid: CBUUID { return CBUUID(string: self.rawValue) }
	}
	
	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ characteristicType.manufacturerName.uuid,
				  characteristicType.modelNumber.uuid,
				  characteristicType.serialNumber.uuid,
				  characteristicType.hardwareRevision.uuid,
				  characteristicType.firmwareRevision.uuid,
				  characteristicType.softwareRevision.uuid,
				  characteristicType.hardwareSerialNumber.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let _ = characteristicType(rawValue: characteristic.uuid.uuidString.uppercased()) { return (true) }
		return false
	}
	
	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mManufacturerNameCharacteristic		= bcsdDISCharacteristic()
		mModelNumberCharacteristic			= bcsdDISCharacteristic()
		mSerialNumberCharacteristic			= bcsdDISCharacteristic()
		mHardwareRevisionCharacteristic 	= bcsdDISCharacteristic()
		mFirmwareRevisionCharacteristic 	= bcsdDISCharacteristic()
		mSoftwareRevisionCharacteristic 	= bcsdDISCharacteristic()
		mHardwareSerialNumberCharacteristic	= bcsdDISCharacteristic()

		super.init()

		mManufacturerNameCharacteristic.failed		= { self.failed?() }
		mModelNumberCharacteristic.failed			= { self.failed?() }
		mSerialNumberCharacteristic.failed			= { self.failed?() }
		mHardwareRevisionCharacteristic.failed		= { self.failed?() }
		mFirmwareRevisionCharacteristic.failed		= { self.failed?() }
		mSoftwareRevisionCharacteristic.failed		= { self.failed?() }
		mHardwareSerialNumberCharacteristic.failed	= { self.failed?() }

	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [String : String] {
		var attributes	= [ String : String ]()
		
		attributes[org_bluetooth_characteristic.manufacturer_name_string.title]	= mModelNumberCharacteristic.value
		attributes[org_bluetooth_characteristic.model_number_string.title]		= mModelNumberCharacteristic.value
		attributes[org_bluetooth_characteristic.serial_number_string.title]		= mSerialNumberCharacteristic.value
		attributes[org_bluetooth_characteristic.hardware_revision_string.title]	= mHardwareRevisionCharacteristic.value
		attributes[org_bluetooth_characteristic.firmware_revision_string.title]	= mFirmwareRevisionCharacteristic.value
		attributes[org_bluetooth_characteristic.software_revision_string.title]	= mSoftwareRevisionCharacteristic.value
		attributes["Hardware Serial Number String"]								= mHardwareSerialNumberCharacteristic.value

		return (attributes)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mManufacturerNameCharacteristic.configured &&
					mModelNumberCharacteristic.configured &&
					mSerialNumberCharacteristic.configured &&
					mHardwareRevisionCharacteristic.configured &&
					mFirmwareRevisionCharacteristic.configured &&
					mSoftwareRevisionCharacteristic.configured &&
					mHardwareSerialNumberCharacteristic.configured)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let enumChar = characteristicType(rawValue: characteristic.uuid.uuidString.uppercased()) {
			switch enumChar {
			case .manufacturerName:
				if let peripheral = pPeripheral {
					mManufacturerNameCharacteristic.didDiscover(peripheral, characteristic: characteristic)
				}
				else { log.e ("Peripheral is nil, cannot configure characteristic") }

			case .modelNumber:
				if let peripheral = pPeripheral {
					mModelNumberCharacteristic.didDiscover(peripheral, characteristic: characteristic)
				}
				else { log.e ("Peripheral is nil, cannot configure characteristic") }

			case .serialNumber:
				if let peripheral = pPeripheral {
					mSerialNumberCharacteristic.didDiscover(peripheral, characteristic: characteristic)
				}
				else { log.e ("Peripheral is nil, cannot configure characteristic") }

			case .hardwareRevision:
				if let peripheral = pPeripheral {
					mHardwareRevisionCharacteristic.didDiscover(peripheral, characteristic: characteristic)
				}
				else { log.e ("Peripheral is nil, cannot configure characteristic") }

			case .firmwareRevision:
				if let peripheral = pPeripheral {
					mFirmwareRevisionCharacteristic.didDiscover(peripheral, characteristic: characteristic)
				}
				else { log.e ("Peripheral is nil, cannot configure characteristic") }

			case .softwareRevision:
				if let peripheral = pPeripheral {
					mSoftwareRevisionCharacteristic.didDiscover(peripheral, characteristic: characteristic)
				}
				else { log.e ("Peripheral is nil, cannot configure characteristic") }

			case .hardwareSerialNumber:
				if let peripheral = pPeripheral {
					mHardwareSerialNumberCharacteristic.didDiscover(peripheral, characteristic: characteristic)
				}
				else { log.e ("Peripheral is nil, cannot configure characteristic") }
			}
		}
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			if let enumChar = characteristicType(rawValue: characteristic.uuid.uuidString.uppercased()) {
				switch enumChar {
				case .manufacturerName		: mManufacturerNameCharacteristic.didUpdateValue(value)
				case .modelNumber			: mModelNumberCharacteristic.didUpdateValue(value)
				case .serialNumber			: mSerialNumberCharacteristic.didUpdateValue(value)
				case .hardwareRevision		: mHardwareRevisionCharacteristic.didUpdateValue(value)
				case .firmwareRevision		: mFirmwareRevisionCharacteristic.didUpdateValue(value)
				case .softwareRevision		: mSoftwareRevisionCharacteristic.didUpdateValue(value)
				case .hardwareSerialNumber	: mHardwareSerialNumberCharacteristic.didUpdateValue(value)
				}
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No data for \(characteristic.prettyID())")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func read() {
		mManufacturerNameCharacteristic.read()
		mModelNumberCharacteristic.read()
		mSerialNumberCharacteristic.read()
		mHardwareRevisionCharacteristic.read()
		mFirmwareRevisionCharacteristic.read()
		mSoftwareRevisionCharacteristic.read()
		mHardwareSerialNumberCharacteristic.read()
	}

}
