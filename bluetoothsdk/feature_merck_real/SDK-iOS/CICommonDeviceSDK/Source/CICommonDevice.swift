//
//  CICommonDevice.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/2/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class CICommonDevice {
	var progress				: ((_ progressCode: CIProgressCode)->())?
	
	var pairingFailure			: ((_ errorCode: CIErrorCode)->())?
	var pairingSuccess			: ((_ attributes: String)->())?

	var measurementFailure		: ((_ errorCode: CIErrorCode)->())?
	var measurementSuccess		: ((_ measurements: String, _ finished: Bool)->())?

	var oktoDisconnect			: ((_ cancelled: Bool)->())?
	
	internal var pAttributes	: [ String : [ String : String ]]!
	internal var pMeasurements	: [[ String : String ]]!
	internal var pIndexes		: [ String : Int ]!
	internal var pPeripheral	: CBPeripheral!
	internal var pIdentifier	: String	= "Unknown"
	internal var pPairing		: Bool
	
	init() {
		pMeasurements	= [[ String : String ]]()
		pPairing		= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pEncodeAttributes(_ attributes: [String : [ String : String ]]) -> String? {
		do {
			let jsonData = try JSONEncoder().encode(attributes)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			else { return nil }
		}
		catch { return nil }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pEncodeSingleAttribute(_ attributes: [ String : String ]) -> String {
		do {
			let jsonData = try JSONEncoder().encode(attributes)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			else { return "" }
		}
		catch { return "" }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pEncodeMeasurements(_ measurements: [[ String : String ]]) -> String {
		do {
			let jsonData = try JSONEncoder().encode(measurements)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			else { return "" }
		}
		catch { return "" }
	}

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	var scan_service		: CBUUID { return (CBUUID(string: org_bluetooth_service.device_information.rawValue)) }
	var discover_services	: [ CBUUID ] { [ CBUUID(string: org_bluetooth_service.device_information.rawValue) ] }
	var identifier: UUID {
		if (pAttributes != nil) {
			if let custom = pAttributes[CIAttributeKeys.custom.rawValue] {
				if let identifier = custom["identifier"] {
					if let uuid = UUID(uuidString: identifier) {
						return (uuid)
					}
				}
			}
		}
		
		return (UUID())
	}
	
	func getCharacteristicUUIDsFor(_ service: String) -> [ CBUUID ] { return ([ CBUUID ]()) }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func pair() {
		pPairing = true
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func measure(_ attributes: String, uom: CIUoM) {
		pPairing	= false
		pIndexes	= [ String : Int ]()
		
		do {
			if let jsonData = attributes.data(using: .utf8) {
				pAttributes	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
			}
			else {
				pAttributes = [ String : [ String : String]]()
			}
		}
		catch {
			log.e ("\(error.localizedDescription)")
			pAttributes = [ String : [ String : String]]()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func measure(_ attributes: String, indexes: String, uom: CIUoM) -> Bool {
		pPairing = false
		
		// Get the attributes
		do {
			if let attributeData = attributes.data(using: .utf8) {
				pAttributes	= try JSONDecoder().decode([ String : [ String : String ]].self, from: attributeData)
			}
			else {
				pAttributes = [ String : [ String : String]]()
			}
		}
		catch {
			log.e ("Could not make attributes dictionary: \(error.localizedDescription)")
			pAttributes = [ String : [ String : String]]()
		}
		
		// Get the indexes
		do {
			if let indexData = indexes.data(using: .utf8) {
				pIndexes	= try JSONDecoder().decode([ String : Int ].self, from: indexData)
			}
			else {
				pIndexes = [ String : Int ]()
			}
		}
		catch {
			log.e ("Could not make indexes dictionary: \(error.localizedDescription)")
			pIndexes = [ String : Int ]()
		}

		return (true)
	}

	func cancel() { }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didConnect(_ peripheral: CBPeripheral) {
		pPeripheral	= peripheral
		pIdentifier	= peripheral.identifier.uuidString
	}
	
	func didDisconnect() { }
	func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) { }
	func didWriteValue(_ characteristic: CBCharacteristic) { }
	func didUpdateValue(_ characteristic: CBCharacteristic) { }
	
	func didUpdateNotificationState(_ characteristic: CBCharacteristic, error: Error?) {
		if let error = error {
			log.e ("'\(characteristic.prettyID())': \(error.localizedDescription)")
		}
		else {
			log.v("'\(characteristic.prettyID())'")
		}
	}
}
