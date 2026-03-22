//
//  obc_date_time.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_date_time: ci_obc_template {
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
		
		if (characteristic.properties.contains(.write)) {
			peripheral.writeValue(ob_date_time.getBluetoothFormatTime(Date()), for: characteristic, type: .withResponse)
		}
			
		if (characteristic.properties.contains(.writeWithoutResponse)) {
			peripheral.writeValue(ob_date_time.getBluetoothFormatTime(Date()), for: characteristic, type: .withoutResponse)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		log.v("Do Nothing")
		self.allConfigured?()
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
			self.allConfigured?()
		}
		else {
			log?.e("No data presented.  Cannot continue")
		}
	}
}
