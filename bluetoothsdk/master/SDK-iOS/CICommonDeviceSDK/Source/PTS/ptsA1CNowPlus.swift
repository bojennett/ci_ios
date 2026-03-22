//
//  ptsAC1NowPlus.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A Bennett on 1/8/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class ptsA1CNowPlus: CICommonDevice {
	
	internal enum state {
		case idle
		case pair_start
		case pair_setTime
	    case pair_serialNumber1
	    case pair_serialNumber2
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_voltage
		case measure_datetime
	    case measure_setTime
		case measure_ready
	    case measure_result1
		case measure_result2
		case measure_error
		case measure_cancelled
	}
	
	internal var mDIS					: obs_device_information!
	internal var mState					: state
	
	internal var mPTSUtilities			: ptsUtilities!
	internal var mPeripheral			: CBPeripheral?
	internal var mRXCharacteristic		: CBCharacteristic?
	internal var mTXCharacteristic		: CBCharacteristic?
	
	internal var mDISServiceDone		: Bool
	internal var mMainServiceDone		: Bool
	
	internal var mEncryptedSerialNumber	: Data!
	internal var mEncryptedResult		: Data!
	internal var mSerialNumber			: ptsSerialNumber!
	internal var mTestResult			: ptsTestResult!
		
	internal var mMeasurements			: [[ String : String ]]!

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal enum serviceUUID: String {
		case main		= "49535343-FE7D-4AE5-8FA9-9FAFD205E455"
		case dis		= "180A"
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal enum characteristicUUID: String {
		case transmit	= "49535343-1E4D-4BD9-BA61-23C647249616"
		case receive	= "49535343-8841-43F4-A8D4-ECBE34729BB3"
	}

	//--------------------------------------------------------------------------------
	//
	// Private structure of all the UUIDs this device implements
	//
	//--------------------------------------------------------------------------------
	internal struct main_uuid {
		static let service			= serviceUUID.main
		static let characteristics	= [
			characteristicUUID.transmit,
			characteristicUUID.receive
		]
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return CBUUID(string: main_uuid.service.rawValue)
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ obs_device_information.scan_service, CBUUID(string: main_uuid.service.rawValue) ]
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
		
		if let serviceUUID = serviceUUID(rawValue: service.uppercased()) {
			switch (serviceUUID) {
			case .main:
				for thisCharacteristic in main_uuid.characteristics {
					uuids.append(CBUUID(string: thisCharacteristic.rawValue))
				}
			case .dis:
				uuids.append(contentsOf: obs_device_information.discover_characteristics())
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
		mDIS					= obs_device_information()
		mState					= .idle
		mMeasurements			= [[ String : String]]()
		
		mMainServiceDone		= false
		mDISServiceDone			= false
		
		mPTSUtilities			= ptsUtilities()
		mSerialNumber			= ptsSerialNumber()
		mTestResult				= ptsTestResult()
		mEncryptedSerialNumber	= Data()
		mEncryptedResult		= Data()
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func pair() {
		mState = .pair_start
		mMainServiceDone	= false
		mDISServiceDone		= false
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
		mState = .measure_start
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
		super.cancel()
		log.v ("Current state is \(mState)")

		switch (mState) {
		case .idle: break
		case .pair_start:
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .pair_setTime,
			 .pair_serialNumber1,
			 .pair_serialNumber2,
			 .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_voltage,
			 .measure_datetime,
			 .measure_setTime,
			 .measure_ready,
			 .measure_result1,
			 .measure_result2,
			 .measure_error,
			 .measure_cancelled:
			mState = .measure_cancelled
			self.oktoDisconnect?(true)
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
		log.v ("")
		
		for thisCharacteristic in characteristics {
			if obs_device_information.hit(thisCharacteristic) {
				mDIS.didDiscoverCharacteristic(thisCharacteristic)
				mDISServiceDone			= true
			}
			else {
				if let uuid = characteristicUUID(rawValue: thisCharacteristic.prettyID()) {
					mMainServiceDone	= true
					switch (uuid) {
					case .receive:		mRXCharacteristic	= thisCharacteristic
					case .transmit:
						mTXCharacteristic	= thisCharacteristic
						mPeripheral?.setNotifyValue(true, for: thisCharacteristic)
					}
				}
				else {
					log.e ("Unknown: \(thisCharacteristic.prettyID())")
				}
			}
		}
		
		if ((mDISServiceDone == true) && (mMainServiceDone == true)) {
			self.progress?(.configuring)

			switch (mState) {
			case .pair_start:		mState = .pair_setTime
			case .measure_start:	mState = .measure_setTime
			default:
				log.e ("Don't know how to transition out of this state: \(mState)")
			}
		}
		
		if ((mState == .pair_setTime) || (mState == .measure_setTime)) {
			DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {	// Gives time for Device Information Service to finish reading
				log.v ("Set Time")
				self.mWriteCommand(self.mPTSUtilities.updateEpoch(Int(Date().timeIntervalSince1970)))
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
		if let uuid = characteristicUUID(rawValue: characteristic.prettyID()) {
			if let value = characteristic.value {
				log.v("characteristic: \(uuid): Data = \(ciUtilities.hexStringFrom(value))")
			}
			else {
				log.v("characteristic: \(uuid)")
			}
			
			if (uuid == .receive) {
				switch (mState) {
				case .idle: break
				case .pair_start: break
				case .pair_setTime:
					mState = .pair_serialNumber1
					log.v ("Get serial number")
					mWriteCommand(mPTSUtilities.getSerialNumber())
				case .pair_serialNumber1: break		// nothing to do here -> will get a notification
				case .pair_serialNumber2: break		// nothing to do here -> will get a notification
				case .pair_complete: self.oktoDisconnect?(false)
				case .pair_cancelled: break			// nothing to do here
				case .measure_start:	break
				case .measure_setTime:
					mState = .measure_voltage
					log.v ("Get voltage")
					mWriteCommand(mPTSUtilities.getVoltage())
				case .measure_voltage:	break		// nothing to do here -> will get a notification
				case .measure_datetime:	break		// nothing to do here -> will get a notification
				case .measure_ready:	break		// nothing to do here -> will get a notification
				case .measure_result1:	break		// nothing to do here -> will get a notification
				case .measure_result2:	break		// nothing to do here -> will get a notification
				case .measure_error:	break		// nothing to do here
				case .measure_cancelled: break		// nothing to do here
				}
			}
			else if (uuid == .transmit) {
				log.v ("(XMIT) + \(mState)")
			}
			else {
				log.e("Don't know what to do with a write to characteristic '\(uuid)'")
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
		log.v (" ")
		super.didConnect(peripheral)
		
		switch (mState) {
		case .pair_start		: self.progress?(.configuring)
		case .pair_cancelled	: return
		case .measure_start		: self.progress?(.configuring)
		case .measure_cancelled	: return
		default:
			log.e ("Nothing to report for status \(mState) on connection")
		}

		mMainServiceDone	= false
		mDISServiceDone		= false
		
		mDIS.didConnect(peripheral, pairing: (mState == .pair_start))
		
		mPeripheral	= peripheral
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
		log.v ("State = \(mState)")
				
		mDIS.didDisconnect()
		
		switch (mState) {
		case .idle:					break	// should not happen
		case .pair_start,
			 .pair_setTime,
			 .pair_serialNumber1,
			 .pair_serialNumber2:
			self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier
			custom["description"]	= mSerialNumber.description
			custom["revision"]		= mSerialNumber.revisionNumber
			custom["radioVersion"]	= mSerialNumber.radioVersion
			custom["macAddress"]	= mSerialNumber.macAddress
			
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
		case .pair_cancelled:	self.pairingFailure?(.cancelled)
		case .measure_start,
			 .measure_voltage,
			 .measure_datetime,
			 .measure_setTime,
			 .measure_ready:
			self.measurementFailure?(.bluetoothCommunicationError)
		case .measure_error:	self.measurementFailure?(.initializationError)
		case .measure_result1:	self.measurementFailure?(.noMeasurement)
		case .measure_result2:
			var measurement						= [ String : String ]()
			measurement["Device ID"]			= mTestResult.deviceID
			measurement["Test ID"]				= mTestResult.testID
			measurement["Test Type"]			= mTestResult.testType
			measurement["Test Result Value"]	= mTestResult.testResultValue
			measurement["Test Result Units"]	= mTestResult.testResultUnits
			measurement["QC Code Result"]		= mTestResult.qcCodeResult
			measurement["Remaining Tests"]		= mTestResult.remainingTests
			measurement["Lot Code"]				= mTestResult.lotCode
			measurement[CIKeys.type.rawValue]	= CIDeviceType.hemoglobin_pts_a1cnowplus.measurementType
			measurement[CIKeys.epoch.rawValue]	= String(format: "%0.0f", mTestResult.epoch)

			mMeasurements				= [[ String : String ]]()
			mMeasurements.append(measurement)

			do {
				let jsonMeasurements	= try JSONEncoder().encode(mMeasurements)
				if let jsonMeasurementString = String(data: jsonMeasurements, encoding: .utf8) {
					self.measurementSuccess?(jsonMeasurementString, true)
				}
				else {
					self.measurementFailure?(.peripheralTokenUnreadable)
				}
			}
			catch {
				self.measurementFailure?(.peripheralTokenUnreadable)
			}
		case .measure_cancelled: self.measurementFailure?(.cancelled)
		}
		
		mState = .idle
		self.progress?(.idle)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			if obs_device_information.hit(characteristic) {
				mDIS.didUpdateValue(characteristic)
			}
			else {
				if let uuid = characteristicUUID(rawValue: characteristic.prettyID()) {
					switch (uuid) {
					case .receive:	log.v ("RECV: \(ciUtilities.hexStringFrom(value))")
					case .transmit:
						log.v ("XMIT: \(ciUtilities.hexStringFrom(value))")
						
						if (mState == .pair_serialNumber1) {
							mEncryptedSerialNumber.append(value)
							mState = .pair_serialNumber2
							break
						}
						
						if (mState == .measure_result1) {
							mEncryptedResult.append(value)
							mState = .measure_result2
							break
						}
						
						var code			= 0
						var decryptValue	: Data!
						
						if (mState == .pair_serialNumber2) {
							mEncryptedSerialNumber.append(value)
							(code, decryptValue) = mPTSUtilities.decryptResponse(mEncryptedSerialNumber)
						}
						else if (mState == .measure_result2) {
							mEncryptedResult.append(value)
							(code, decryptValue) = mPTSUtilities.decryptResponse(mEncryptedResult)
						}
						else {
							(code, decryptValue) = mPTSUtilities.decryptResponse(value)
						}

						if (code == 0) {
							log.v ("Decrypted Result: \(ciUtilities.hexStringFrom(decryptValue))")
							let packetType	= mPTSUtilities.getPacketType(decryptValue)
							if (packetType == .error) {
								mGiveUp("Error status returned") }
							else {
								var paramType	: ptsUtilities.parameterType	= .unknown
								if (packetType == .deviceStatus) {
									paramType = mPTSUtilities.getParameterType(decryptValue)
								}

								switch (mState) {
								case .idle:				break	// shouldn't happen
								case .pair_start:		break	// shouldn't happen
								case .pair_setTime:		break	// shouldn't happen
								case .pair_complete:	break	// shouldn't happen
								case .pair_cancelled:	break	// shouldn't happen
								case .measure_start:	break	// shouldn't happen
								case .measure_setTime:	break	// shouldn't happen
								case .measure_cancelled:	break	// shouldn't happen

								case .pair_serialNumber1:
									log.e ("Should not have gotten here.  Should have broken out earlier in check")
								case .pair_serialNumber2:
									if (packetType == .serialNumber) {
										let result = mSerialNumber.parse(decryptValue)
										
										if (result == true) {
											//mSerialNumber.dump()
											mState = .pair_complete
											log.v ("Pairing Done")
											self.oktoDisconnect?(false)
										}
										else {
											mGiveUp("Serial Number not right!")
										}
									}
									else {
										mGiveUp("Expecting a serial number response.  Instead got: \(packetType)")
									}
									break
								case .measure_voltage:
									if (packetType == .deviceStatus) {
										if (paramType == .voltage) {
											let (result, value) = ptsVoltage.parse(decryptValue)
											
											if (result == true) {
												log.v ("Voltage: \(value)")
												
												mState = .measure_datetime
												mWriteCommand(mPTSUtilities.getDateTime())
											}
											else {
												mGiveUp("Invalid voltage parameter response")
											}
										}
										else {
											mGiveUp("Expecting a voltage parameter response: Instead got: \(paramType)")
										}
									}
									else {
										mGiveUp("Expecting a device status response (voltage).  Instead got: \(packetType)")
									}
								case .measure_datetime:
									if (packetType == .deviceStatus) {
										if (paramType == .date_time) {
											let (result, date) = ptsDateTime.parse(decryptValue)
											
											if (result == true) {
												log.v ("Dock date/time: \(date)")
												mState = .measure_ready
												log.v ("Play 'I am ready' tone")
												mWriteCommand(mPTSUtilities.playMultipleTones())
											}
											else {
												mGiveUp("Date/Time not right!")
											}
										}
										else {
											mGiveUp("Expecting a date/time parameter response.  Instead got: \(paramType)")
										}
									}
									else {
										mGiveUp("Expecting a device status response (date-time).  Instead got: \(packetType)")
									}
									break
								case .measure_ready:
									mState = .measure_result1	// Just wait for results - do not care about the result
								case .measure_result1:	break	// shouldn't happen
								case .measure_result2:
									log.v ("Decrypted result: \(ciUtilities.hexStringFrom(decryptValue))")
									let result = mTestResult.parse(decryptValue)
									
									if (result == false) {
										mState = .measure_error
									}
									
									self.oktoDisconnect?(false)
								case .measure_error:	break	// shouldn't happen
								}
							}
						}
						else {
							mGiveUp("Decryption failed with status: \(code)")
						}
					}
				}
				else {
					log.v ("Unknown: \(characteristic.prettyID())")
				}
			}
		}
		else {
			log.v ("\(characteristic.prettyID()): No data")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mGiveUp(_ logMessage: String) {
	    log.e (logMessage)
		self.oktoDisconnect?(false)
    }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mWriteCommand(_ command: Data) {
		if let characteristic = mRXCharacteristic {
			mPeripheral?.writeValue(command, for: characteristic, type: .withResponse)
		}
		else { log.e ("mRXCharacteristic is null") }
	}

}
