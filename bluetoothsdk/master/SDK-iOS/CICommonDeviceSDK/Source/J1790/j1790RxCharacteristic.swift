//
//  j1790RxCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 8/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class j1790RxCharacteristic: ci_obc_template {
	var receivedBattery: ((_ isOK: Bool)->())?
	var receivedMacAddress: ((_ isOK: Bool)->())?
	var receivedSoftwareVersionNumber: ((_ isOK: Bool)->())?
	var receivedSetTime: ((_ isOK: Bool)->())?
	var receivedSendMotorVibration: ((_ isOK: Bool)->())?
	var receivedGetTotalStepsData: (()->())?
	
	override class var uuid: CBUUID { return CBUUID(string: "FFF7".uppercased()) }
	
	internal enum responseCodes: UInt8 {
		case readDeviceBatteryOK				= 0x13
		case readDeviceBatteryFail				= 0x93
		case readMacAddressOK					= 0x22
		case readMacAddressFail					= 0x92
		case readSoftwareVersionNumberOK		= 0x27
		case readSoftwareVersionNumberFail		= 0x97
		case setTimeOK							= 0x01
		case setTimeFail						= 0x81
		case sendMotorVibrationOK				= 0x36
		case sendMotorVibrationFail				= 0xb6
		case getTotalStepsData					= 0x51
		case getDetailedStepsData				= 0x52
	}
	
	internal var mTotalSteps	: [[ String : String ]]?
	
	//--------------------------------------------------------------------------------
	// Function Name: mParseTotalStepData
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseTotalStepData(_ data: Data) {
		log.w ("   Total Step Data: \(ciUtilities.hexStringFrom(data))")
		if (data.count > 2) {
			var index = 0
			while ((index + 27) < data.count) {
				let step_data	= data.subdata(in: Range(index...(index + 26)))
				log.w ("Group of Step data: \(ciUtilities.hexStringFrom(step_data))")
				
				var date = ""
				if let year = Int(String(format: "%X", step_data[2])) {
					date = String(format:"%04d-%02X-%02X", year + 2000, step_data[3], step_data[4])
				}
				
				let steps		= Int(ciUtilities.toLittleEndianUInt32(step_data.subdata(in: Range( 5...8))))
				let time		= Int(ciUtilities.toLittleEndianUInt32(step_data.subdata(in: Range( 9...12))))
				let distance	= Int(ciUtilities.toLittleEndianUInt32(step_data.subdata(in: Range(13...16)))) * 10 // meters
				let calories	= Int(ciUtilities.toLittleEndianUInt32(step_data.subdata(in: Range(17...20)))) * 10 // calories
				let percent		= Int(ciUtilities.toLittleEndianUInt16(step_data.subdata(in: Range(21...22))))
				let fast_time	= Int(ciUtilities.toLittleEndianUInt32(step_data.subdata(in: Range(23...26))))
				index = index + 27
				
				var total_step	= [ String : String ]()
				total_step["Date"]			= date
				total_step["Steps"]			= String(format: "%d", steps)
				total_step["Active Time"]	= String(format: "%d", time)
				total_step["Distance"]		= String(format: "%d", distance)
				total_step["Calories"]		= String(format: "%d", calories)
				total_step["Percent Goal"]	= String(format: "%d", percent)
				total_step["Exercise Time"]	= String(format: "%d", fast_time)
				
				mTotalSteps?.append(total_step)
				
				log.v ("\(total_step)")
			}

			let final_data = data.subdata(in: Range(index...(data.count - 1)))
			log.w ("LAST Group of Step data: \(ciUtilities.hexStringFrom(final_data))")
			if (final_data.count == 2) {
				if (final_data[1] == 0xFF) {
					self.receivedGetTotalStepsData?()
				}
			}
		}
		else {
			if (data[1] == 0xFF) {
				self.receivedGetTotalStepsData?()
			}
		}
	}

	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		
		mTotalSteps	= [[ String : String ]]()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdateNotificationState
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("Notifying: \(isNotifying)")
	}

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		log.v ("\(ciUtilities.hexStringFrom(data))")
		mConfigured = true
				
		if let data = data {
			if let responseCode = responseCodes(rawValue: data[0]) {
				DispatchQueue.main.async {	// Ensure callbacks are on main thread
					log.v ("Response code: \(responseCode)")
					switch (responseCode) {
					case .readDeviceBatteryOK:
						if (ciUtilities.checkChecksum(data)) {
							let battery	= Int(data[1])
							
							self.pAttributes["Battery"]		= String(format: "%d", battery)
							self.receivedBattery?(true)
						}
						else { self.receivedBattery?(false) }
						
					case .readDeviceBatteryFail: self.receivedBattery?(false)
						
					case .readMacAddressOK:
						if (ciUtilities.checkChecksum(data)) {
							self.pAttributes["Mac Address"]	= String(format: "%02X:%02X:%02X:%02X:%02X:%02X", data[1], data[2], data[3], data[4], data[5], data[6])
							self.receivedMacAddress?(true)
						}
						else { self.receivedMacAddress?(false) }

					case .readMacAddressFail:	self.receivedMacAddress?(false)
						
					case .readSoftwareVersionNumberOK:
						if (data.count == 20) {
							self.pAttributes["Software Version"]	= String(format:"V%X%X%X%X", data[1], data[2], data[3], data[4])
							
							if let year = Int(String(format: "%X", data[5])) {
								self.pAttributes["Date"]			= String(format:"%04d-%02X-%02X", year + 2000, data[6], data[7])
							}
							self.pAttributes["Model"]				= String(format:"%c%02X%02X-%d", data[8], data[9], data[10], data[11])
							self.pAttributes["Hardware Version"]	= String(format:"%d", data[12])

							self.receivedSoftwareVersionNumber?(true)
						}
						else { self.receivedSoftwareVersionNumber?(false) }
						
					case .readSoftwareVersionNumberFail: self.receivedSoftwareVersionNumber?(false)

					case .setTimeOK:
						if (ciUtilities.checkChecksum(data)) { self.receivedSetTime?(true) }
						else { self.receivedSetTime?(false) }

					case .setTimeFail:	self.receivedSetTime?(false)
						
					case .sendMotorVibrationOK:
						if (ciUtilities.checkChecksum(data)) { self.receivedSendMotorVibration?(true) }
						else { self.receivedSendMotorVibration?(false) }
						
					case .sendMotorVibrationFail: self.receivedSendMotorVibration?(false)
					
					case .getTotalStepsData:
						self.mParseTotalStepData(data)
						
					case .getDetailedStepsData:
						log.w ("Total Steps Data: \(ciUtilities.hexStringFrom(data))")
					}
				}
			}
			else {
				log.e ("Unknown response code: \(String(format: "%02x", data[0]))")
			}
		}
	}

}
