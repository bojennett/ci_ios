//
//  obc_current_time.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/24/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class obc_current_time: ci_obc_template {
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
		
		if ((characteristic.properties.contains(.indicate)) ||
				(characteristic.properties.contains(.indicateEncryptionRequired)) ||
				(characteristic.properties.contains(.notify)) ||
				(characteristic.properties.contains(.notifyEncryptionRequired))) {
			enableNotifications()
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
