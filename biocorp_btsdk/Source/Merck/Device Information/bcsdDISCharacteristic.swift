//
//  bcsdDISCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/14/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdDISCharacteristic: bcsd_char_template {
	
	var value: String = "UNKNOWN"
	
	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		super.didDisconnect()
		value	= "UNKNOWN"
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

				if let test = String(data: decryptedData, encoding: .utf8) { value = test }

				log.v ("Decrypted data: \(decryptedData.hexString) -> \(value)")
				self.pConfigured = true
			}
			else {
				log.e ("Decryption not successful")
				self.failed?()
			}
		}
		else {
			log.e ("Data is nil.  Cannot continue")
			self.failed?()
		}
	}
	
}
