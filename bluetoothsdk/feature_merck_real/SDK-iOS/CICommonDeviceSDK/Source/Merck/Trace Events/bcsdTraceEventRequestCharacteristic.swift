//
//  bcsdTraceEventRequestCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdTraceEventRequestCharacteristic: bcsd_char_template {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E371") }
	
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

	//--------------------------------------------------------------------------------
	// Function Name: didDiscover
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			//log.v ("Encrypted data: \(data.hexString)")
			let decryptedData = bcsdUtilities.decrypt(data)
			
			if let decryptedData = decryptedData {
				pAddRawEntry(decryptedData, stripCRC: false)

				log.v ("Decrypted data: \(decryptedData.hexString)")
			}
		}
	}
	
}
