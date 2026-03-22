//
//  ihMambo2.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/16/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class ihMambo2: CICommonDevice {
	enum state {
		case idle
		case start
		case login1
		case login2
		case devinfo1
		case devinfo2
		case usrinfo1
		case usrinfo2
		case data1
		case dataN
		case data_response
		case cancelled
		case complete
	}
	
	var weight		: Double	= 0.0
	var height		: Double	= 0.0
	var target		: Double	= 0.0
	var targetState	: CITargetState	= .steps

	internal let mServiceUUID							= "a500".uppercased()

	internal var mDIS									: obs_device_information
	internal var mState									: state
	internal var mPairing								: Bool
	
	internal var mConnectionInitiationCharacteristic	: CBCharacteristic?
	internal var mWriteCharacteristic					: CBCharacteristic?
	internal var mDataCharacteristic					: CBCharacteristic?

	internal var mUserInformation2ndFrame				: Data?

	internal var mTimer									: Timer?
	internal var mReceivingData							: Bool

	internal var mMeasurements							: ihMambo2Measurements?
	internal var mNotificationPackage					: ihMambo2NotificationPackage?

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return CBUUID(string: mServiceUUID)
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ obs_device_information.scan_service,
				 CBUUID(string: mServiceUUID) ]
	}
	

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal enum characteristicUUID: String {
		case connectionInitiation	= "A501"
		case write					= "A502"
		case data					= "A503"
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	@objc internal func mTimerFired(timer: Timer?) {
		mState	= .complete
		self.oktoDisconnect?(false)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// This timer is reset every time new data comes in from the device, so it is
	// only 2 seconds after the last received data that it will fire.  This only
	// applies to measurements.  When pairing, the device will disconnect after
	// pairing is complete through the operationg system UX.
	//
	//--------------------------------------------------------------------------------
	internal func mTimerInitialize() {
		if let timer = mTimer { timer.invalidate() }
		if (mPairing == false) {
			mTimer = Timer.scheduledTimer(timeInterval: 2.0, target: self, selector: #selector(mTimerFired), userInfo: nil, repeats: false)
		}
	}
	
	internal func mTimerStop() {
		if let timer = mTimer { timer.invalidate() }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getCharacteristicUUIDsFor(_ service: String) -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		if let uuid = org_bluetooth_service(rawValue: service.uppercased()) {
			switch (uuid) {
			case .device_information:	uuids.append(contentsOf: obs_device_information.discover_characteristics())
			default: break
			}
		}
		else {
			if (service.uppercased() == mServiceUUID) {
				uuids.append(CBUUID(string: characteristicUUID.connectionInitiation.rawValue))
				uuids.append(CBUUID(string: characteristicUUID.write.rawValue))
				uuids.append(CBUUID(string: characteristicUUID.data.rawValue))
			}
			else {
				log.e ("Do not know which characteristics to return for service: \(service)")
			}
		}
		
		return (uuids)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mPairing				= false
		mState					= .idle
		mDIS					= obs_device_information()
		mMeasurements			= ihMambo2Measurements()
		mNotificationPackage	= ihMambo2NotificationPackage()
		mReceivingData			= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func pair() {
		mPairing			= true
		mState				= .start
		self.progress?(.searching)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func measure(_ attributes: String, uom: CIUoM) {
		super.measure(attributes, uom: uom)
		mPairing			= false
		mState				= .start
		self.progress?(.searching)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func cancel() {
		log.v ("Cancel called: Current state is: \(mState)")

		switch (mState) {
		case .idle: break
		case .start:
			if (mPairing == true) {
				self.pairingFailure?(.cancelled)
			}
			else {
				self.measurementFailure?(.cancelled)
			}
			mState = .idle
		case .login1,
			 .login2,
			 .devinfo1,
			 .devinfo2,
			 .usrinfo1,
			 .usrinfo2,
			 .data1,
			 .dataN,
			 .data_response:
			mState = .cancelled
			self.oktoDisconnect?(true)
		case .cancelled: break
		case .complete: break
		}
	}

	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		
		switch (mState) {
		case .start,
			 .login1:
			mState = .login1
			self.progress?(.configuring)
		default:
			log.e ("didDiscoverCharacteristics: Do not know what to do in state: \(mState)")
		}
		
		for characteristic in characteristics {
			if      obs_device_information.hit(characteristic) { mDIS.didDiscoverCharacteristic(characteristic) }
			else {
				if let uuid = characteristicUUID(rawValue: characteristic.prettyID()) {
					log.v ("didDiscoverCharacteristic: \(uuid)")

					switch uuid {
					case .connectionInitiation:
						mConnectionInitiationCharacteristic = characteristic
						if (mState == .login1) { pPeripheral?.setNotifyValue(true, for: characteristic) }
						
					case .write	: mWriteCharacteristic = characteristic
					case .data	:
						mDataCharacteristic = characteristic
						if (mState == .login1) { pPeripheral?.setNotifyValue(true, for: characteristic) }
					}
				}
				else {
					log.e ("Unknown: \(characteristic.prettyID())")
				}
			}
		}
		
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		let uuidString = characteristic.prettyID()

		if      obs_device_information.hit(characteristic) { mDIS.didWriteValue(characteristic) }
		else {
			if let uuid = characteristicUUID(rawValue: characteristic.prettyID()) {
				log.v ("\(uuid)")

				switch uuid {
				case .connectionInitiation:
					break
				case .write:
					switch (mState) {
					case .login2: mState = .devinfo1
					case .usrinfo1:
						if let frame2 = mUserInformation2ndFrame {
							log.v ("WRITE \(ciUtilities.hexStringFrom(frame2)) to WRITE CHAR")

							if let peripheral = pPeripheral, let characteristic = mWriteCharacteristic {
								mState = .usrinfo2
								DispatchQueue.main.async {
									peripheral.writeValue(frame2, for: characteristic, type: .withResponse)
								}
							}
							else { log.e ("Either the peripheral or the write characteristic is nil") }
						}
						else {
							log.e ("2nd frame of user information is not valid.  Do not know what to do")
						}
					case .usrinfo2:
						if (mPairing == false) { self.progress?(.measuring) }
						mState = .data1
					case .data_response:
						if let command = mNotificationPackage?.command {
							log.v ("Finished write response to a data package: Package was \(command)")
						}
						else {
							log.v ("Finished write response to a data package: Package was UNKNOWN")
						}
						mState = .data1
					default:
						log.e ("Do not know what to do on a write to \(uuid) in state \(mState)")
					}
				case .data:
					break
				}
			}
			else {
				log.e ("didWriteValue characteristic: \(uuidString) - Do not know this characteristic")
			}
			
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)
		
		if (mPairing == true) { mTimerInitialize() }
		else {
			if (mState == .start) {
				if let custom = pAttributes[CIAttributeKeys.custom.rawValue] {
					if let identifier = custom["identifier"] {
						if (identifier != peripheral.identifier.uuidString) {
							self.measurementFailure?(.peripheralNotSupported)
							return
						}
						else { mTimerInitialize() }
					}
					else {
						self.measurementFailure?(.peripheralTokenUnreadable)
						return
					}
				}
				else {
					self.measurementFailure?(.peripheralTokenUnreadable)
					return
				}
			}
		}
		
		mDIS.didConnect(peripheral, pairing: mPairing)
		
		switch (mState) {
		case .start: self.progress?(.configuring)
		default:
			log.e ("Nothing to report for status \(mState) on connection")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		super.didDisconnect()
		log.v ("")
		
		mDIS.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .start,
			 .login1,
			 .login2,
			 .devinfo1,
			 .devinfo2,
			 .usrinfo1,
			 .usrinfo2:
			mTimerStop()
			if (mPairing == true) { self.pairingFailure?(.bluetoothCommunicationError) }
			else {
				self.measurementFailure?(.bluetoothCommunicationError)
			}
		case .cancelled:
			mTimerStop()
			if (mPairing == true) { self.pairingFailure?(.cancelled) }
			else { self.measurementFailure?(.cancelled) }
		case .data1,
			 .dataN,
			 .data_response:
			mTimerStop()
			if (mPairing == true) { self.pairingFailure?(.bluetoothCommunicationError) }
			else { self.measurementFailure?(.noMeasurement) }
		case .complete:
			if (mPairing == true) {
				var custom				= [ String : String ]()
				custom["identifier"]	= pIdentifier
				
				pAttributes				= [ String : [ String : String ] ]()
				pAttributes[CIAttributeKeys.device_information_service.rawValue]		= mDIS.getAttributes()
				pAttributes[CIAttributeKeys.custom.rawValue]	= custom
				
				do {
					let jsonAttributes	= try JSONEncoder().encode(pAttributes)
					if let jsonAttributesString = String(data: jsonAttributes, encoding: .utf8) {
						self.pairingSuccess?(jsonAttributesString)
					}
					else {
						self.pairingFailure?(.peripheralTokenUnreadable)
					}
				}
				catch {
					self.pairingFailure?(.peripheralTokenUnreadable)
				}
			}
			else {
				if let measurements = mMeasurements?.build() {
					if (measurements.count > 0) {
						pMeasurements.append(measurements)
						
						do {
							let jsonData = try JSONEncoder().encode(pMeasurements)
							if let jsonString = String(data: jsonData, encoding: .utf8) {
								// measurements are supposed to be an array of string/string, but we have arrays as our result, so clean up extra inserted quotes
								var cleanString = jsonString.replacingOccurrences(of: "\\", with: "")
								cleanString = cleanString.replacingOccurrences(of: "\"[", with: "[")
								cleanString = cleanString.replacingOccurrences(of: "]\"", with: "]")
								self.measurementSuccess?(cleanString, true)
							}
							else {
								self.measurementFailure?(.peripheralTokenUnreadable)
							}
						}
						catch {
							self.measurementFailure?(.peripheralTokenUnreadable)
						}
					}
					else {
						self.measurementFailure?(.noMeasurement)
					}
				}
				else {
					self.measurementFailure?(.noMeasurement)
				}
			}
		}
		
		self.progress?(.idle)
		mState = .idle
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic, error: Error?) {
		let uuidString = characteristic.prettyID()

		if let uuid = characteristicUUID(rawValue: uuidString) {
			if let error = error {
				log.e ("didUpdateNotificationState \(uuid): Error = \(error)")
			}
			else {
				log.v ("didUpdateNotificationState \(uuid)")
			}
		}
		else {
			if let error = error {
				log.e ("didUpdateNotificationState '\(uuidString)': Do not know this characteristic: Error = \(error)")
			}
			else {
				log.e ("didUpdateNotificationState '\(uuidString)': Do not know this characteristic")
			}
		}
	}
		
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		let uuidString = characteristic.prettyID()
		
		if let value = characteristic.value {
			if      obs_device_information.hit(characteristic) { mDIS.didUpdateValue(characteristic) }
			else {
				if let uuid = characteristicUUID(rawValue: uuidString) {
					log.v ("\(uuid): (0x\(ciUtilities.hexStringFrom(value)))")
					
					switch (uuid) {
					case .connectionInitiation:
						switch (mState) {
						case .login1:
							mTimerInitialize()
							if (ihMamboUtilities.isStartFrame(value) == true) {
								ihMamboUtilities.parseLogin1(value)
								mState = .login2
							}
							else {
								log.e ("Did not get valid start of frame package in \(mState).  Exiting")
								self.oktoDisconnect?(false)
							}
						case .login2:
							mTimerInitialize()
							if (ihMamboUtilities.isStartFrame(value) == false) {
								ihMamboUtilities.parseLogin2(value)
								
								if let peripheral = pPeripheral, let characteristic = mWriteCharacteristic {
									let response	= ihMamboUtilities.createLoginResponse()

									DispatchQueue.main.async {
										peripheral.writeValue(response, for: characteristic, type: .withResponse)
									}
								}
								else { log.e ("Either the peripheral or the write characteristic is nil") }
							}
							else {
								log.e ("Did not get valid additional frame package in \(mState).  Exiting")
								self.oktoDisconnect?(false)
							}
						default: break
						}
					case .write:
						break
					case .data:
						switch (mState) {
						case .devinfo1:
							mTimerInitialize()
							if (ihMamboUtilities.isStartFrame(value) == true) {
								mNotificationPackage?.create(value)
								if let command = mNotificationPackage?.command {
									log.w ("Expected received length: \(mNotificationPackage?.length ?? 0), for command: \(command)")
									mState = .devinfo2
								}
								else {
									log.w ("Expected received length: \(mNotificationPackage?.length ?? 0), for UNKNOWN command: \(String(format: "0x%02X", mNotificationPackage?.data?[2] ?? 0x00))")
								}
							}
							else {
								log.e ("Did not get valid start of frame package in \(mState).")
							}
						case .devinfo2:
							mTimerInitialize()
							if (ihMamboUtilities.isStartFrame(value) == false) {
								mNotificationPackage?.add(value)
								ihMamboUtilities.parseDeviceInformation(mNotificationPackage?.data)

								let (user_info0, user_info1)	= ihMamboUtilities.createUserInformationPackage(mNotificationPackage?.header, weight: weight, height: height, target: target, targetState: targetState)
								mUserInformation2ndFrame		= user_info1

								if let peripheral = pPeripheral, let characteristic = mWriteCharacteristic {
									mState	= .usrinfo1
									log.v ("WRITE \(ciUtilities.hexStringFrom(user_info0)) to WRITE CHAR")
									
									DispatchQueue.main.async {
										peripheral.writeValue(user_info0, for: characteristic, type: .withResponse)
									}
								}
								else { log.e ("Either the peripheral or the write characteristic is nil") }
							}
							else {
								log.e ("Did not get valid additional frame package in \(mState).")
							}
							break
						case .data1:
							mTimerInitialize()
							if (ihMamboUtilities.isStartFrame(value) == true) {
								mReceivingData = true
								mNotificationPackage?.create(value)
								if let command = mNotificationPackage?.command {
									mState = .dataN
									log.w ("Expected received length: \(mNotificationPackage?.length ?? 0), for command: \(command)")
								}
								else {
									log.w ("Expected received length: \(mNotificationPackage?.length ?? 0), for UNKNOWN command: \(String(format: "0x%02X", mNotificationPackage?.data?[2] ?? 0x00))")
								}
							}
							else {
								log.e ("Did not get valid start of frame package in \(mState).")
							}
						case .dataN:
							mTimerInitialize()

							if (ihMamboUtilities.isStartFrame(value) == false) {
								mNotificationPackage?.add(value)

								if let data = mNotificationPackage?.data {
									if let length = mNotificationPackage?.length {
										if (length > data.count) {
											log.v ("Expecting more data: Expected = \(length) bytes.  Have = \(data.count) bytes")
										}
										else {
											log.v ("Got all data:  Expected = \(length).  Have = \(data.count) bytes")
											
											mState = .data_response
											
											// If pairing generate a bogus response to just initiate the pairing process and not wipe out any user data
											if (mPairing == true) {
												mState = .complete
												let response = ihMamboUtilities.createDataResponse(nil, .unknown, true)

												if let peripheral = pPeripheral, let characteristic = mWriteCharacteristic {
													DispatchQueue.main.async {
														peripheral.writeValue(response, for: characteristic, type: .withResponse)
													}
												}
											}
											else {
												if let response = mMeasurements?.parse(mNotificationPackage) {
													if let peripheral = pPeripheral, let characteristic = mWriteCharacteristic {
														mState	= .data_response
														mReceivingData = false
													
														DispatchQueue.main.async {
															peripheral.writeValue(response, for: characteristic, type: .withResponse)
														}
													}
													else { log.e ("Either the peripheral or the write characteristic is nil") }
												}
												else {
													log.e ("Could not parse response")
												}
											}
										}
									}
								}
								else {
									log.e ("No data received.  This is... weird")
								}
							}
							else {
								log.e ("Did not get valid additional frame package in \(mState).")
							}
						default:
							log.e ("Do not know what to do with received data in \(mState)")
						}
					}
				}
				else {
					log.e ("Unknown: \(uuidString)")
				}
			}
		}
		else {
			if      obs_device_information.hit(characteristic) {
				log.e ("\(uuidString): No data - should not have gotten here!")
			}
			else {
				if let uuid = characteristicUUID(rawValue: uuidString) {
					log.e ("\(uuid): No data - what?)")
				}
				else {
					log.e ("\(uuidString): No data")
				}
			}
		}
	}

}

