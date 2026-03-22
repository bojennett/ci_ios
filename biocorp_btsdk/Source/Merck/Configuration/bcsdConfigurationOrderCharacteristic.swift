//
//  bcsdConfigurationOrderCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/7/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdConfigurationOrderCharacteristic: bcsd_char_template {
	
	private enum commandCode: UInt8 {
		case startAutoCalibration		= 0x00
		case factoryReset				= 0x01
		case setBodyMounted				= 0x02
		case setBodyUnmounted			= 0x03
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E391") }

	//--------------------------------------------------------------------------------
	// Function Name: didDiscover
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)

		self.pConfigured = true
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: mEncryptAndSend
	//--------------------------------------------------------------------------------
	//
	// Encrypt the data and send it
	//
	//--------------------------------------------------------------------------------
	private func mEncryptAndSend(_ code: commandCode) {
		var data	= Data([code.rawValue])
		
		let crc		= bcsdUtilities.getCRC(data)
		let crcData	= crc.leData16
		data.append(contentsOf: crcData)
		
		let encryptedData = bcsdUtilities.encrypt(data, key: key, seed: seed)
		
		if let encryptedData = encryptedData {
			if let peripheral = pPeripheral, let characteristic = pCharacteristic {
				
				log.v ("Encrypted Data: \(encryptedData.hexString)")
				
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
	// Function Name: reset
	//--------------------------------------------------------------------------------
	//
	// Send a reset to the device to put it into factory reset
	//
	//--------------------------------------------------------------------------------
	func reset() {
		mEncryptAndSend(.factoryReset)
	}
}
