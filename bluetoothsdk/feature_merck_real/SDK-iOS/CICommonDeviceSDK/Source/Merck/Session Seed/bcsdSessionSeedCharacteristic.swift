//
//  bcsdSessionSeedCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdSessionSeedCharacteristic: bcsd_char_template {
	
	var receivedSeed: (()->())?
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E311") }
		
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			pAddRawEntry(data, stripCRC: false)

			let seed = data.subdata(in: 1..<17)
			
			bcsdUtilities.seed = seed
			
			self.mConfigured = true
			self.receivedSeed?()
		}
		else {
			log.e ("Data is nil.  Cannot continue")
			self.failed?()
		}
	}
	
}
