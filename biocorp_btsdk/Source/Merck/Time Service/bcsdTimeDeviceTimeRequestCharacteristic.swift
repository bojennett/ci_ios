//
//  bcsdTimeDeviceTimeRequestCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/27/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdTimeDeviceTimeRequestCharacteristic: bcsd_char_template {
	
	var offset					: Int = -1
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E3B1") }
	
	//--------------------------------------------------------------------------------
	// Function Name: didDiscover
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		log.v ("Configured")
		self.pConfigured	= true
	}

	//--------------------------------------------------------------------------------
	// Function Name: didWriteValue
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		log.v ("Do nothing")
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
			//log.v ("Encrypted data: \(data.hexString)")
			let decryptedData = bcsdUtilities.decrypt(data, key: key, seed: seed)
			
			if let decryptedData = decryptedData {
				pAddRawEntry(decryptedData, stripCRC: false)

				log.v ("Decrypted data: \(decryptedData.hexString)")
			}
		}
	}
		
	
	//--------------------------------------------------------------------------------
	// Function Name: mEncryptAndSend
	//--------------------------------------------------------------------------------
	//
	// Encrypt the data and send it
	//
	//--------------------------------------------------------------------------------
	func mEncryptAndSend(_ time: Int) {
		var data	= time.leData32

		let crc		= bcsdUtilities.getCRC(data)
		let crcData	= crc.leData16
		data.append(contentsOf: crcData)

		let encryptedData = bcsdUtilities.encrypt(data, key: key, seed: seed)
		
		if let encryptedData = encryptedData {
			if let peripheral = pPeripheral, let characteristic = pCharacteristic {
				
				//log.v ("Encrypted Data: \(encryptedData.hexString)")

				DispatchQueue.main.async {
					peripheral.writeValue(encryptedData, for: characteristic, type: .withoutResponse)
				}
			}
			else {
				log.v ("Peripheral or characteristic is null.  Cannot continue")
				self.failed?()
			}
		}
		else {
			log.e ("Encryption not successful")
			self.failed?()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: setTime
	//--------------------------------------------------------------------------------
	//
	// Reset the initiali offset
	//
	//--------------------------------------------------------------------------------
	func setTime() {
		log.v ("Set Time to '0'")
		mEncryptAndSend(0)
	}

	//--------------------------------------------------------------------------------
	// Function Name: unlock
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func unlock() {
		let time	= Int(Date().timeIntervalSince1970)
		let delta	= time - offset

		log.v ("Now = \(time).  Estimated Device Time: '\(offset)'.  Send delta = '\(delta)'")

		mEncryptAndSend(delta)
	}
}
