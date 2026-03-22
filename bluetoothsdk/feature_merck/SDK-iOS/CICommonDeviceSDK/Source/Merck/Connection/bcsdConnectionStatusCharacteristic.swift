//
//  bcsdConnectionStatusCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdConnectionStatusCharacteristic: bcsd_char_template {
	
	var sendRegistration: (()->())?
	var getSeed: (()->())?
		
	internal var mHaveSentRegistration	= false // Sometimes after sending registration, it sends the same code back to send registration again.
	internal var mHasBeenDiscovered		= false	// The simulator (at least) sometimes generates multiple discoveries for some reason
	internal var mHaveSentSeedRequest	= false
	internal var mTimeIsVerified		= false
	internal var mRTCBlock				= [ Int : bcsdRawTimeDatum ]()

	internal var mRTCID					= -1

	var timeVerified	: Bool { return mTimeIsVerified }
	var rtcID			: Int { return mRTCID }
	
	var time_info		: [ bcsdRawTimeDatum ] {
		var objects	= [ bcsdRawTimeDatum ]()
		
		let keys = Array(mRTCBlock.keys)
		if let last_key = keys.sorted().last {
			if let block = mRTCBlock[last_key] { objects.append(block) }
		}
		
		var lastOne				= bcsdRawTimeDatum()
		lastOne.timestamp_GL	= Int(Date().timeIntervalSince1970)
		if let rid = Int(bcsdUtilities.rID) { lastOne.rid		= rid }
		lastOne.rtc_id			= bcsdUtilities.rtcID
		lastOne.offset			= bcsdUtilities.offset

		objects.append(lastOne)
		
		return (objects)
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E301") }
	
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
		mRTCID					= -1
		mRTCBlock.removeAll()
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
					self.mConfigured = true

					switch (state) {
					case 0x00:
						pAttributes["Paired"]			= "\(false)"
						pAttributes["Time Verified"]	= "\(false)"
						
						if (mHaveSentRegistration == false) {
							mHaveSentRegistration = true
							self.sendRegistration?()
						}
					case 0x01:
						pAttributes["Paired"]			= "\(true)"
						pAttributes["Time Verified"]	= "\(false)"

						let registration_id	= data.subdata(in: Range(2...5)).leInt
						let rtc_id			= data.subdata(in: Range(6...7)).leUInt16
						let uniqute_id		= data.subdata(in: Range(8...11)).leInt
						
						mRTCID				= Int(rtc_id)
						
						if (pPairing) {
							pAttributes["Registration ID"]	= "\(registration_id)"
							pAttributes["RTC ID"]			= "\(rtc_id)"
							pAttributes["Unique ID"]		= "\(uniqute_id)"
						}
						else {
							if (Int(bcsdUtilities.rID) != registration_id) {
								log.e ("Paired registration ID '\(bcsdUtilities.rID)' does not match Incoming registration ID '\(registration_id)'.  Not continuing measurement")
								self.failed?()
								return
							}
							else {
								log.v ("Paired registration ID: \(bcsdUtilities.rID) matches Incoming registration ID: \(registration_id).  Can continue measurement")
							}
							
							if (Int(bcsdUtilities.rtcID) != rtc_id) {
								log.v ("RTC ID has changed from \(bcsdUtilities.rtcID) to \(rtc_id)")
								
								var thisBlock			= bcsdRawTimeDatum()
								thisBlock.timestamp_GL	= Int(Date().timeIntervalSince1970)
								if let rid = Int(bcsdUtilities.rID) { thisBlock.rid		= rid }
								thisBlock.rtc_id		= bcsdUtilities.rtcID
								thisBlock.offset		= bcsdUtilities.offset
								
								mRTCBlock[bcsdUtilities.rtcID]	= thisBlock
							}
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
						pAttributes["Paired"]			= "\(true)"
						pAttributes["Time Verified"]	= "\(true)"
						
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
