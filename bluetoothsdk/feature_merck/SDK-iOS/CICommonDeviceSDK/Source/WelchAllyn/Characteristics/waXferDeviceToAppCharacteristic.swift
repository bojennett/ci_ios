//
//  waXferDeviceToAppCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/24/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class waXferDeviceToAppCharacteristic: waCommonCharacteristic {
	var passwordReceived: (()->())?
	var randomNumberReceived: (()->())?
	var ackDisconnectReceived: (()->())?
	var unknownReceived: ((_ command: UInt8)->())?
	
	internal var mPassword			: UInt32
	internal var mRandomNumber		: UInt32
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParsePassword(_ value: Data) {
		let passwordBytes	= value.subdata(in: Range(1...4))
		mPassword			= ciUtilities.toLittleEndianUInt32(passwordBytes)
		log.v ("\(passwordBytes.hexString), \(String(format: "%08x", mPassword))")
		
		passwordReceived?()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseRandomNumber(_ value: Data) {
		let ranNumberData	= value.subdata(in: Range(1...4))
		mRandomNumber		= ciUtilities.toLittleEndianUInt32(ranNumberData)
		log.v ("\(ranNumberData.hexString) - \(String(format: "0x%08x", mRandomNumber))")
		
		randomNumberReceived?()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mPassword		= 0
		mRandomNumber	= 0
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setPassword(_ password: UInt32) { mPassword = password }
	func getPassword() -> UInt32 { return mPassword }
	func getRandomNumber() -> UInt32 { return mRandomNumber }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		self.enableNotifications()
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
			if let command = commandCode(rawValue: data[0]) {
				switch command {
				case .password:			self.mParsePassword(data)
				case .randomNumber:		self.mParseRandomNumber(data)
				case .ack_disconnect:	self.ackDisconnectReceived?()
				default:				self.unknownReceived?(data[0])
				}
			}
			else {
				self.unknownReceived?(data[0])
			}
		}
		else {
			log?.e ("No data received.  Cannot continue")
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
		log.e ("Don't know what to do")
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("")
	}
	
}
