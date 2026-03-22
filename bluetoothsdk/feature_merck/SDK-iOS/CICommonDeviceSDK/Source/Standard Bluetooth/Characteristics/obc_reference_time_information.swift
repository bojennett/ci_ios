//
//  obc_reference_time_information.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/24/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_reference_time_information: ci_obc_template {
	var epoch						: Double
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		epoch		= 0.0
		super.init()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
				
		if (characteristic.properties.contains(.read)) {
			peripheral.readValue(for: characteristic)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			epoch = ob_date_time.getEpoch(data)
			log.v("Epoch: \(epoch)")
			self.allConfigured?()
		}
		else {
			log?.e ("No data presented.  Cannot continue")
		}
	}
}
