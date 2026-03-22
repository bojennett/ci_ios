//
//  bcsdTimeCurrentDeviceTimeCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/27/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdTimeCurrentDeviceTimeCharacteristic: bcsd_char_template {
	
	internal var mHaveOffset		: Bool	= false
	
	var haveOffset: Bool { return mHaveOffset }
	
	var receivedOffset: ((_ offset: Int)->())?
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E3B2") }
	
	//--------------------------------------------------------------------------------
	// Function Name: didConnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didConnect(_ pairing: Bool) {
		super.didConnect(pairing)
		
		mHaveOffset		= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didConnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		super.didDisconnect()
		mHaveOffset		= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdateNotificationState
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		if (isNotifying) {
			log.v ("Indications enabled")
			self.pConfigured = true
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
			//log.v ("Encrypted data: \(data.hexString)")
			let decryptedData = bcsdUtilities.decrypt(data, key: key, seed: seed)
			
			if let decryptedData = decryptedData {
				pAddRawEntry(decryptedData, stripCRC: true)

				log.v ("Decrypted data: \(decryptedData.hexString)")
				
				let crc = bcsdUtilities.getCRC(decryptedData)
				if (crc == 0) {
					let time	= Int(Date().timeIntervalSince1970)
					let offset	= time - decryptedData.subdata(in: Range(0 ... 3)).leInt
					log.v ("Peripheral Offset: \(offset)")
					receivedOffset?(offset)
					mHaveOffset	= true
				}
				else {
					log.e ("Bad CRC")
					self.failed?()
				}
			}
		}
	}
}
