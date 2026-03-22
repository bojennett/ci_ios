//
//  bcsdConnectionStatusCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdConnectionStatusCharacteristic: bcsd_char_template {
	
	var sendRegistration: (()->())?
	var getSeed: (()->())?
	var time_info: ((_ info: bcsdRawTimeDatum)->())?
		
	internal var mHaveSentRegistration	= false // Sometimes after sending registration, it sends the same code back to send registration again.
	internal var mHasBeenDiscovered		= false	// The simulator (at least) sometimes generates multiple discoveries for some reason
	internal var mHaveSentSeedRequest	= false
	internal var mTimeIsVerified		= false
	
	var offset			: Int	= -1
	var rtc_id			: Int	= -1
	var rID				: Int	= 0
	var lostPower		: Bool	= false

	var timeVerified	: Bool { return mTimeIsVerified }
		
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E301") }
	

	//--------------------------------------------------------------------------------
	// Function Name: sendTimeInfo()
	//--------------------------------------------------------------------------------
	//
	// This will force a send of time info, either because we got information from
	// the device, or because we were asked to by a higher level call
	//
	//--------------------------------------------------------------------------------
	func sendTimeInfo() {
		var info			= bcsdRawTimeDatum()
		info.timestamp_GL	= Int(Date().timeIntervalSince1970)
		info.rid			= rID
		info.offset			= offset
		info.rtc_id			= self.rtc_id
		log?.v ("Sending time_info callback: RID = '\(info.rid)'")
		
		time_info?(info)
	}

	//--------------------------------------------------------------------------------
	// Function Name: didConnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didConnect(_ pairing: Bool) {
		super.didConnect(pairing)
		
		mHaveSentRegistration	= false // Sometimes after sending registration, it sends the same code back to send registration again.
		mHasBeenDiscovered		= false	// The simulator (at least) sometimes generates multiple discoveries for some reason
		mHaveSentSeedRequest	= false
		mTimeIsVerified			= false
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
		
		lostPower				= false
		mHaveSentRegistration	= false
		mHasBeenDiscovered		= false
		mHaveSentSeedRequest	= false
		mTimeIsVerified			= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			log.v ("Data: \(data.hexString)")
			let crc = bcsdUtilities.getCRC(data)
			
			if (crc == 0) {
				pAddRawEntry(data, stripCRC: true)

				let state			= data[0]
				let error			= data[1]

				if (error == 0) {
					self.pConfigured = true

					switch (state) {
					case 0x00:
						
						if (mHaveSentRegistration == false) {
							mHaveSentRegistration = true
							self.sendRegistration?()
						}
					case 0x01:
						let registration_id	= data.subdata(in: Range(2...5)).leInt
						let rtc_id			= Int(data.subdata(in: Range(6...7)).leUInt16)
						//let unique_id		= data.subdata(in: Range(8...11)).leInt
												
						if (pPairing) {
							rID					= registration_id
							self.rtc_id			= rtc_id
						}
						else {
							if (Int(rID) != registration_id) {
								log.e ("Paired registration ID '\(rID)' does not match Incoming registration ID '\(registration_id)'.  Not continuing measurement")
								self.failed?()
								return
							}
							else {
								log.v ("Paired registration ID: \(rID) matches Incoming registration ID: \(registration_id).  Can continue measurement")
							}
							
							if (Int(rtc_id) != self.rtc_id) {
								log.v ("RTC ID has changed from \(self.rtc_id) to \(rtc_id)")

								lostPower			= true
								self.rtc_id			= rtc_id
								offset				= Int(Date().timeIntervalSince1970)
							}

							sendTimeInfo()
						}
						
						if (mHaveSentSeedRequest == false) {
							mHaveSentSeedRequest = true
							self.getSeed?()
						}
						else {
							log.e ("Already sent the seed request")
						}
						
					case 0x02:
						mTimeIsVerified					= true
						
						log.v ("App time-management verified")
						
						if (mHaveSentSeedRequest == false) {
							mHaveSentSeedRequest = true
							self.getSeed?()
						}
						else {
							log.e ("Already sent the seed request")
						}

					default: log.e ("Do not know state: \(state)")
					}
					
					self.complete?(pRawData)
				}
				else {
					log.e ("Got an error.  Hmmmm....")
				}
			}
			else {
				log.e ("Bad CRC received: \(String(format: "0x%04X", crc))")
				self.failed?()
			}
			
		}
		else {
			log.e ("No data received")
			self.failed?()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		log.v ("")
		super.didDiscover(peripheral, characteristic: characteristic)

		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			log.v ("Enable notifications")
			peripheral.setNotifyValue(true, for: characteristic)
		}
		else {
			log.e ("Either the peripheral or characteristic is nil")
			self.failed?()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("Is Notifying: \(isNotifying)")
		if (isNotifying) {
			if (!mHasBeenDiscovered) {
				mHasBeenDiscovered = true
				if let peripheral = pPeripheral, let characteristic = pCharacteristic {
					log.v ("Read")
					DispatchQueue.main.async { peripheral.readValue(for: characteristic) }
				}
				else {
					log.e ("Either the peripheral or characteristic is nil")
					self.failed?()
				}
			}
		}
	}
}
