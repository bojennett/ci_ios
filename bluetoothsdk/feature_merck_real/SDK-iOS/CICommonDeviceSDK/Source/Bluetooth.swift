//
//  Bluetooth.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class Bluetooth: NSObject {
	internal var mCentralManager	: CBCentralManager?
	internal var mPeripheral		: CBPeripheral?

	var retrying = false
	
	internal var miHealthAuth			: iHealthAuthorize? = nil
	internal var mAliveCorAuth			: AliveCorAuthorize? = nil
	internal var mAliveCorAttributes	: String = ""
	internal var mDevice				: Device!
	
	internal var mSmartDotScanner		: bcsdScanner?
	
	var iHealthAuthorizeSuccess		: (()->())?
	var iHealthAuthorizeFailure		: ((_ error: String)->())?

	var ready						: ((_ isReady: Bool)->())?
	
	var progress					: ((_ type: CIDeviceType, _ progress: CIProgressCode)->())?
	var pairingFailure				: ((_ type: CIDeviceType, _ errorCode: CIErrorCode)->())?
	var pairingSuccess				: ((_ type: CIDeviceType, _ attributes: String)->())?

	var measurementSuccess			: ((_ type: CIDeviceType, _ measurements: String, _ finished: Bool)->())?
	var measurementFailure			: ((_ type: CIDeviceType, _ errorCode: CIErrorCode)->())?

	override init() {
		#if !targetEnvironment(simulator)
		self.mCentralManager	= CBCentralManager()
		self.miHealthAuth		= iHealthAuthorize()
		self.mAliveCorAuth		= AliveCorAuthorize()
		#endif
		self.mDevice			= Device()
		super.init()
		
		self.mCentralManager?.delegate = self

		#if !targetEnvironment(simulator)
		miHealthAuth?.success = { self.iHealthAuthorizeSuccess?() }
		miHealthAuth?.failure = { error in self.iHealthAuthorizeFailure?(error) }
		
		mAliveCorAuth?.success	= {
			log?.v ("mAliveCorAuth SUCCESS.  Start measurement")

			DispatchQueue.main.async {
				if let object = self.mDevice.object {
					object.measure(self.mAliveCorAttributes, uom: .None)
				}
				else {
					self.measurementFailure?(.ekg_alivecor, .initializationError)
				}
			}
		}
		
		mAliveCorAuth?.failure = { error in
			DispatchQueue.main.async {
				self.measurementFailure?(.ekg_alivecor, .initializationError)
			}
		}
		#endif
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getiHealthAuthorization(_ filePath: String) {
		#if !targetEnvironment(simulator)
		miHealthAuth?.go(filePath)
		#endif
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private func mStart(_ deviceType: CIDeviceType, pairing: Bool, attributes: String, indexes: String, uom: CIUoM) {
		var device			: CICommonDevice?
		var ts28b			: iHealthTS28B?
		
		switch (deviceType) {
		case .weightscale_welchallyn_rpmscale100	: device = waRPMScale100()
		case .weightscale_ihealth_hs4				: device = iHealthHS4()
		case .weightscale_ihealth_hs4s				: device = iHealthHS4()
		case .weightscale_and_352ble				: device = and352BLE()
		case .weightscale_andesfit_b883				: device = adfB883()
		case .weightscale_fora_tngscale				: device = foraTNGScale()
		case .weightscale_beurer_by90				: device = beurer_by90()
		case .weightscale_ihealth_hs2s				: device = iHealthHS2S()
		case .bpcuff_welchallyn_surebp				: device = waSureBP()
		case .bpcuff_and_651ble						: device = and651BLE()
		case .bpcuff_and_651bles					: device = and651BLE()
		case .bpcuff_ihealth_bp5					: device = iHealthBP5()
		case .bpcuff_omron_6350						: device = omronBP()
		case .bpcuff_omron_7000						: device = omronBP()
		case .bpcuff_omron_7450						: device = omronBP()
		case .bpcuff_omron_9210						: device = omronBP()
		case .bpcuff_andesfit_b102w					: device = adfB102W()
		case .bpcuff_fora_p20b						: device = foraP20B()
		case .bpcuff_cvs_800						: device = microlifebp800()
		case .bpcuff_ihealth_kn550bt				: device = iHealthKN550BT()
		case .pulseox_nonin_3230					: device = nonin3230()
		case .pulseox_ihealth_po3					: device = iHealthPO3()
		case .pulseox_andesfit_b06					: device = adfB06()
		case .pulseox_fora_tngspo2					: device = foraTNGSPO2()
		case .glucose_roche_accuchekguide			: device = rocheAccuChek()
		case .glucose_roche_accuchekinstant			: device = rocheAccuChek()
		case .hemoglobin_pts_a1cnowplus				: device = ptsA1CNowPlus()
		case .glucose_fora_premiumv10				: device = foraPremiumV10()
		case .activity_indiehealth_mambo2			: device = ihMambo2()
		case .activity_j1790						: device = j1790()
		case .thermometer_ihealth_ts28b				: ts28b = iHealthTS28B()
		case .thermometer_andesfit_ab38a			: device = adfB38A()
		case .thermometer_fora_ir20b				: device = foraIR20()
		case .ekg_alivecor							: device = AliveCor()
		case .injection_biocorp_smartdot			: device = biocorp_smartdot()
		default:
			log.e ("\(deviceType.name) NOT SUPPORTED!")
			return
		}
		
		if let test = device	{ mDevice.object	= test }
		if let test = ts28b		{ mDevice.ts28b		= test }
		mDevice.type		= deviceType
		mDevice.isPairing	= pairing
		
		if (pairing == false) {
			if (deviceType != .ekg_alivecor) {
				mDevice.setAttributes(attributes)
			}
		}

		if (deviceType == .thermometer_ihealth_ts28b)  {
			if let object = mDevice.ts28b {
				object.progress				= { progress in self.progress?(deviceType, progress) }
				object.pairingSuccess		= { attributes in self.pairingSuccess?(deviceType, attributes) }
				object.pairingFailure		= { error in self.pairingFailure?(deviceType, error) }
				object.measurementSuccess	= { measurements, finished in self.measurementSuccess?(deviceType, measurements, finished) }
				object.measurementFailure	= { error in self.measurementFailure?(deviceType, error) }
				
				if (pairing) {
					object.oktoDisconnect		= { cancelled in
						if let peripheral = self.mPeripheral {
							if (peripheral.state == .connected) {
								self.mCentralManager?.cancelPeripheralConnection(peripheral)
							}
							else {
								if (cancelled) {
									self.pairingFailure?(deviceType, .cancelled)
								}
								else {
									self.pairingFailure?(deviceType, .initializationError)
								}
							}
						}
						else {
							if (cancelled) {
								self.pairingFailure?(deviceType, .cancelled)
							}
							else {
								self.pairingFailure?(deviceType, .initializationError)
							}
						}
					}
				}
				else {
					object.oktoDisconnect		= { cancelled in
						if let peripheral = self.mPeripheral {
							if (peripheral.state == .connected) {
								self.mCentralManager?.cancelPeripheralConnection(peripheral)
							}
							else {
								if (cancelled) {
									self.measurementFailure?(deviceType, .cancelled)
								}
								else {
									self.measurementFailure?(deviceType, .noMeasurement)
								}
							}
						}
						else {
							if (cancelled) {
								self.measurementFailure?(deviceType, .cancelled)
							}
							else {
								self.measurementFailure?(deviceType, .noMeasurement)
							}
						}
					}
				}

				log.v ("Scanning for an iHealth TS28B device")
				if (pairing) {
					object.pair()
				}
				else {
					object.measure(attributes, uom: uom)
				}
			}
		}
		else {
			if let object = mDevice.object {				
				if (deviceType == .activity_indiehealth_mambo2) {
					let tracker = object as! ihMambo2
					tracker.weight		= gblWeight
					tracker.height		= gblHeight
					tracker.targetState	= gblTargetState
					tracker.target		= gblTarget
				}
				
				object.progress				= { progress in self.progress?(deviceType, progress) }
				object.pairingSuccess		= { attributes in self.pairingSuccess?(deviceType, attributes) }
				object.pairingFailure		= { error in self.pairingFailure?(deviceType, error) }
				object.measurementSuccess	= { measurements, finished in self.measurementSuccess?(deviceType, measurements, finished) }
				object.measurementFailure	= { error in self.measurementFailure?(deviceType, error) }
				
				if (pairing) {
					object.oktoDisconnect	= { cancelled in
						if let peripheral = self.mPeripheral {
							if (peripheral.state == .connected) {
								if (deviceType == .injection_biocorp_smartdot) {
									DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
										self.mSmartDotScanner?.disconnect(peripheral)
									})
								}
								else {
									self.mCentralManager?.cancelPeripheralConnection(peripheral)
								}
							}
							else {
								if (cancelled) {
									self.pairingFailure?(deviceType, .cancelled)
								}
								else {
									self.pairingFailure?(deviceType, .initializationError)
								}
							}
						}
						else {
							if (cancelled) {
								self.pairingFailure?(deviceType, .cancelled)
							}
							else {
								self.pairingFailure?(deviceType, .initializationError)
							}
						}
					}
				}
				else {
					object.oktoDisconnect		= { cancelled in
						if let peripheral = self.mPeripheral {
							if (peripheral.state == .connected) {
								if (deviceType == .injection_biocorp_smartdot) {
									self.mSmartDotScanner?.disconnect(peripheral)
								}
								else {
									self.mCentralManager?.cancelPeripheralConnection(peripheral)
								}
							}
							else {
								if (cancelled) {
									self.measurementFailure?(deviceType, .cancelled)
								}
								else {
									self.measurementFailure?(deviceType, .noMeasurement)
								}
							}
						}
						else {
							if (cancelled) {
								self.measurementFailure?(deviceType, .cancelled)
							}
							else {
								self.measurementFailure?(deviceType, .noMeasurement)
							}
						}
					}
				}
				
				
				if (pairing) { object.pair() }
				else {
					
					// For AliveCor, have to authorize before starting measurement..
					if (deviceType.AliveCorCertRequired == true) {
						#if !targetEnvironment(simulator)
						mAliveCorAttributes = attributes
						
						log?.v ("Authorizing before starting measurement")
						do {
							if let jsonData = attributes.data(using: .utf8) {
								let dict	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
								if let custom = dict["custom"] {
									if let url = custom["url"],
									   let bundleID = custom["bundleID"],
									   let partnerID = custom["partnerID"],
									   let teamID = custom["teamID"],
									   let isDebug = custom["isDebug"] {
										let debug = (isDebug as NSString).boolValue
										mAliveCorAuth?.go(url: url, bundleID: bundleID, partnerID: partnerID, teamID: teamID, isDebug: debug)
									}
									else {
										self.measurementFailure?(.ekg_alivecor, .peripheralTokenUnreadable)
									}
								}
								else {
									self.measurementFailure?(.ekg_alivecor, .peripheralTokenUnreadable)
								}
							}
							else {
								self.measurementFailure?(.ekg_alivecor, .peripheralTokenUnreadable)
							}
						}
						catch {
							log.e ("Can't parse attributes: \(error.localizedDescription)")
							self.measurementFailure?(.ekg_alivecor, .peripheralTokenUnreadable)
						}

						#endif
					}
					else {
						if (deviceType == .injection_biocorp_smartdot) {
							if (object.measure(attributes, indexes: indexes, uom: uom) == false) {
								log.e ("Error starting the measurement - attributes or indexes must have an issue")
								log.e ("Attributes : '\(attributes)'")
								log.e ("Indexes    : '\(indexes)'")
								measurementFailure?(deviceType, .peripheralTokenUnreadable)
								return
							}
						}
						else {
							object.measure(attributes, uom: uom)
						}
					}
				}
	
				if (deviceType.iHealthCertRequired == true) {
					log.v ("Scanning for '\(deviceType.name)'.  Use iHealth SDK")	// Don't actively scan ourselves - iHealth SDK does that
				}
				else if (deviceType.AliveCorCertRequired == true) {
					log.v ("Scanning for '\(deviceType.name)'.  Use AliveCorSDK")	// Don't actively scan ourselves - AliveCor SDK does that
				}
				else {
					switch (deviceType) {
					case .injection_biocorp_smartdot:
						if let biocorp = device as? biocorp_smartdot {
							log.v ("Scanning for '\(deviceType.name)'.  Scan directly from device")
							mSmartDotScanner = bcsdScanner(biocorp)
							mSmartDotScanner?.ready = { ready in
								if (ready) {
									self.mSmartDotScanner?.scan()
								}
							}
							
							mSmartDotScanner?.didDiscover = { peripheral in
								self.mDevice.peripheral	= peripheral
								peripheral.delegate	= self
								
								self.mSmartDotScanner?.stop()
								self.mSmartDotScanner?.connect(peripheral)
							}
							
							mSmartDotScanner?.didConnect = { peripheral in
								self.mPeripheral	= peripheral
								
								if let object = self.mDevice.object, let peripheral = self.mDevice.peripheral {
									object.didConnect(peripheral)
									peripheral.discoverServices(object.discover_services)
								}
							}
							
							mSmartDotScanner?.didFailToConnect = {
								self.mDevice.object?.didDisconnect()
							}
							
							mSmartDotScanner?.didDisconnectPeripheral = {
								if let object = self.mDevice.object {
									object.didDisconnect()
								}
							}
							
							mSmartDotScanner?.start(pairing)
						}
						else {
							log.e ("Error.  Cannot find the device to start scanning")
							if (pairing) { pairingFailure?(deviceType, .sdkNotInitialized) }
							else { measurementFailure?(deviceType, .sdkNotInitialized) }
						}
					case .hemoglobin_pts_a1cnowplus,
						 .activity_j1790:
						log.v ("Scanning for '\(deviceType.name)'.  No scanning UUID")
						self.mCentralManager?.scanForPeripherals(withServices: nil, options: nil)
					default:
						log.v ("Scanning for '\(deviceType.name)'. Scanning UUID = \(object.scan_service.uuidString.uppercased())")
						self.mCentralManager?.scanForPeripherals(withServices: [object.scan_service], options: nil)
					}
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
	func pair(_ deviceType: CIDeviceType) {
		#if !targetEnvironment(simulator)
		mStart(deviceType, pairing: true, attributes: "", indexes: "", uom: CIUoM.None)
		#endif
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func measure(_ deviceType: CIDeviceType, attributes: String, indexes: String, uom: CIUoM) {
		#if !targetEnvironment(simulator)
		mStart(deviceType, pairing: false, attributes: attributes, indexes: indexes, uom: uom)
		#endif
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func cancel() {
		
		self.mCentralManager?.stopScan()
		self.mSmartDotScanner?.stop()
		
		if let device = mDevice {
			if let object = device.object {
				object.cancel()
			}
			
			if let ts28b = device.ts28b {
				ts28b.cancel()
			}
		}
	}
}

extension Bluetooth: CBCentralManagerDelegate {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func centralManagerDidUpdateState(_ central: CBCentralManager) {
		log.v("centralManagerDidUpdateState")
		
		DispatchQueue.main.async {
			if (central.state != .poweredOn) {
				log.e ("Bluetooth not powered on");
				self.ready?(false)
			}
			else {
				log.v ("Bluetooth on");
				self.ready?(true)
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
	func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
		log.v("didConnect")
		
		self.mCentralManager?.stopScan()
		self.mPeripheral	= peripheral
		
		if let object = mDevice.object {
			self.mCentralManager?.stopScan()
			object.didConnect(peripheral)
			peripheral.discoverServices(object.discover_services)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
		log.e("didFailToConnect")
		mDevice.object?.didDisconnect()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
		log.v("didDiscover: \(peripheral) -> \(mDevice.isPairing)")
				
		if ((mDevice.isPairing) || (mDevice.isEmulated) || (mDevice.compareUUID.lowercased() == peripheral.identifier.uuidString.lowercased())) {
			switch (mDevice.type) {
			case .hemoglobin_pts_a1cnowplus:
				// When scanning for PTS, I have to scan for "all" devices and then find the PTS.  The company won't (or can't) find the
				// the advertisement service UUID, so I can't just scan for that type!
				if let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String {
					if (name.starts(with: "PTS-")) {
						mDevice.peripheral	= peripheral
						peripheral.delegate	= self
						
						self.mCentralManager?.stopScan()
						self.mCentralManager?.connect(peripheral, options: nil)
					}
				}
			case .activity_j1790:
				// When scanning for J1790, I have to scan for "all" devices and then find the J1799.  The doesn't advertise a service
				if let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String {
					if (name.starts(with: "J1790-")) {
						mDevice.peripheral	= peripheral
						peripheral.delegate	= self
						
						self.mCentralManager?.stopScan()
						self.mCentralManager?.connect(peripheral, options: nil)
					}
				}
			default:
				mDevice.peripheral	= peripheral
				peripheral.delegate	= self
				
				self.mCentralManager?.stopScan()
				self.mCentralManager?.connect(peripheral, options: nil)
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
	func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
		if let object = mDevice.object {
			object.didDisconnect()
		}
	}
}
	
extension Bluetooth: CBPeripheralDelegate {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
		if let error = error {
			log.e ("\(error.localizedDescription)")
			return
		}
		
		for service in peripheral.services ?? [] {
			log.v ("didDiscoverService: \(service.prettyID()) -> \(service.uuid)")
			
			if let object = mDevice.object {
				let char_uuids = object.getCharacteristicUUIDsFor(service.prettyID())
				peripheral.discoverCharacteristics(char_uuids, for: service)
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
	func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
		if let error = error {
			log.e ("\(error.localizedDescription)")
			return
		}
		
		if let object = mDevice.object {
			object.didDiscoverCharacteristics(service.characteristics ?? [])
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
		if let object = mDevice.object {
			object.didUpdateNotificationState(characteristic, error: error)
		}
		else {
			if let error = error {
				log.e ("didUpdateNotificationStateFor: '\(characteristic.prettyID())' - Error: \(error.localizedDescription)")
			}
			else {
				if let enumCharacteristic = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
					log.v("didUpdateNotificationStateFor: '\(enumCharacteristic.title)' [\(characteristic.prettyID())]")
				}
				else {
					log.v("didUpdateNotificationStateFor: '\(characteristic.prettyID())'")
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
	func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor descriptor: CBDescriptor, error: Error?) {
		if let error = error {
			log.e ("didUpdateValueFor descriptor \(descriptor.prettyID()): ERROR - \(error.localizedDescription)")
			return
		}
		
		if let value = descriptor.value {
			log.v ("didUpdateValueFor descriptor \(descriptor.prettyID()): \(value as? Data ?? Data())")
		}
		else {
			log.v ("didUpdateValueFor descriptor \(descriptor.prettyID()): No data")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func peripheral(_ peripheral: CBPeripheral, didWriteValueFor descriptor: CBDescriptor, error: Error?) {
		log.v("didWriteValueFor descriptor \(descriptor.prettyID())")
		
		if let error = error {
			log.e ("didWriteValueFor descriptor \(descriptor.prettyID()) Error: \(error.localizedDescription)")
			return
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
		if let object = mDevice.object {
			object.didUpdateValue(characteristic)
		}
		else {
			if let error = error {
				if let enumCharacteristic = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
					log.e ("didUpdateValueFor characteristic: '\(enumCharacteristic.title)' [\(characteristic.prettyID())]: ERROR - \(error.localizedDescription)")
				}
				else {
					log.e ("didUpdateValueFor characteristic: '\(characteristic.prettyID())': ERROR - \(error.localizedDescription)")
				}
			}
			else {
				if let enumCharacteristic = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
					log.v ("didUpdateValue \(enumCharacteristic)")
				}
				else {
					log.e ("didUpdateValue (UNKNOWN)): \(characteristic.prettyID())")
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
	func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
		if let object = mDevice.object {
			object.didWriteValue(characteristic)
		}
		else {
			if let error = error {
				if let enumCharacteristic = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
					log.e ("didWriteValueFor characteristic: '\(enumCharacteristic.title)' [\(characteristic.prettyID())]: ERROR - \(error.localizedDescription)")
				}
				else {
					log.e ("didWriteValueFor characteristic: '\(characteristic.prettyID())': ERROR - \(error.localizedDescription)")
				}
			}
			else {
				if let enumCharacteristic = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
					log.v ("didWriteValueFor \(enumCharacteristic)")
				}
				else {
					log.e ("didWriteValueFor (UNKNOWN)): \(characteristic.prettyID())")
				}
			}
		}
	}
	
}
