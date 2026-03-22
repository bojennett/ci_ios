//
//  bcsdScanner.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/5/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdScanner: NSObject {
	
	internal var mCentralManager	: CBCentralManager?
	internal var mScanning			: Bool
	internal var mPairing			: Bool
		
	struct DeviceStruct {
		var rssi		: Int
		var peripheral	: CBPeripheral?
		
		init(_ rssi: Int, _ peripheral: CBPeripheral) {
			self.rssi		= rssi
			self.peripheral	= peripheral
		}
		
		init(_ rssi: Int) {
			self.rssi		= rssi
		}
	}
	
	internal var mDeviceList		: [ String : DeviceStruct ]
	
	internal var mTimer				: Timer?
	
	var ready: ((_ ready: Bool)->())?
	var didConnect: ((_ id: String, _ peripheral: CBPeripheral, _ pairing: Bool)->())?
	var didFailToConnect: ((_ id: String, _ pairing: Bool)->())?
	var didDiscover: ((_ id: String, _ peripheral: CBPeripheral, _ pairing: Bool)->())?
	var didDisconnectPeripheral: ((_ id: String, _ peripheral: CBPeripheral, _ pairing: Bool)->())?

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	@objc internal func mTimerFired(timer: Timer?) {
		
		var foundDevice	= DeviceStruct(-100)
		for id in mDeviceList.keys {
			if let device = mDeviceList[id] {
				log.v ("id: \(id) -> Mac: \(device.peripheral?.prettyID) -> RSSI = \(device.rssi)")
				if (mDeviceList[id]!.rssi > foundDevice.rssi) {
					foundDevice = device
				}
			}
		}
		
		if let peripheral = foundDevice.peripheral {
			DispatchQueue.main.async {
				self.didDiscover?(peripheral.prettyID, peripheral, self.mPairing)
			}
		}
		else {
			DispatchQueue.main.async { self.mTimerInitialize() }
		}
	}

	internal func mTimerInitialize() {
		if let timer = mTimer { timer.invalidate() }
		mTimer = Timer.scheduledTimer(timeInterval: 5.0, target: self, selector: #selector(mTimerFired), userInfo: nil, repeats: false)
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
	override init() {
		mScanning	= false
		mPairing	= false
		mDeviceList	= [ String : DeviceStruct ]()
		
		super.init()
		
		self.mCentralManager	= CBCentralManager()
		self.mCentralManager?.delegate = self
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func scan(_ pairing: Bool) -> Bool {
		log.v ("Pairing = \(pairing)")
		
		if let central = mCentralManager {
			if (central.state != .poweredOn) {
				log.e ("Bluetooth not powered on")
				return false
			}
		}
		
		if (mScanning) {
			log.e ("Was already scanning - apparently")
			return false
		}
		
		mPairing	= pairing
		mDeviceList.removeAll()
		
		mScanning = true
		if (mPairing) { mTimerInitialize() }
		
		var options	= [String : Any]()
		options[CBCentralManagerScanOptionAllowDuplicatesKey]		= true
		
		log.v ("Launching Bluetooth scan")
		self.mCentralManager?.scanForPeripherals(withServices: [biocorp_smartdot.scan_service], options: options)
		
		return true
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func stop() {
		log.v ("")
		
		if (mScanning == false) { return }
		
		if let timer = mTimer { timer.invalidate() }
		self.mCentralManager?.stopScan()
		
		mScanning	= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func connect(_ peripheral: CBPeripheral) {
		log.v ("\(peripheral.prettyID)")
		self.mCentralManager?.connect(peripheral, options: nil)
	}
	
	func disconnect(_ peripheral: CBPeripheral) {
		log.v ("\(peripheral.prettyID)")
		self.mCentralManager?.cancelPeripheralConnection(peripheral)
	}
}

extension bcsdScanner: CBCentralManagerDelegate {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func centralManagerDidUpdateState(_ central: CBCentralManager) {
		log.v ("")
		
		DispatchQueue.main.async {
			if (central.state != .poweredOn) {
				log.e ("Bluetooth not powered on")
				self.mPairing	= false
				self.mScanning	= false
				self.ready?(false)
			}
			else {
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
		log.v ("didConnect: \(peripheral.prettyID)")
		
		DispatchQueue.main.async { self.didConnect?(peripheral.prettyID, peripheral, self.mPairing) }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
		if let error = error {
			log.e ("didFailToConnect: \(peripheral.prettyID) - \(error.localizedDescription)")
		}
		
		DispatchQueue.main.async { self.didFailToConnect?(peripheral.prettyID, self.mPairing) }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// This is where we scan for a period of time to find the closest device
	//
	//--------------------------------------------------------------------------------
	func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
		var passedPower	= false
		var passedHash	= false
		var id = ""
		
		log?.v ("didDiscover: \(peripheral.prettyID).  Pairing = \(mPairing).  RSSI = \(RSSI.intValue)")
	
		// The Biocorp device is utterly ridiculous and randomizes the mac address.  This is so completely dumb i can't believe
		// it's real.  However, some of the service data does not change.  The upper 16-bit can be used during pairing to find
		// the device.  This value, after pairing, changes every hour, so I'm not sure this will fully work.
		if let serviceData = advertisementData[CBAdvertisementDataServiceDataKey] {
			if let serviceDataDict = serviceData as? Dictionary<CBUUID, Data> {
				if let serviceData = serviceDataDict[biocorp_smartdot.scan_service] {
					id  = (serviceData.subdata(in: Range(0...1))).hexValue
				}
				else {
					log.e ("No service data bytes:  Skip")
					return
				}
			}
			else {
				log.e ("No service data dictionary:  Skip")
				return
			}
		}
		else {
			log.e ("No service data:  Skip")
			return
		}

		if (mPairing) {
			if (RSSI.intValue > -90) {	// Merck wants this filter in for dumb reasons
				if let powerData = advertisementData[CBAdvertisementDataTxPowerLevelKey] {
					if ((powerData as! Int) < 0) {
						
						// START: This block is because it seems the simulator, when paired, will still report -1 as its TX power.  Sigh...
						var previouslyPaired	= false
						if ((powerData as! Int) == -1) {
							if let pairedDevices = globalPairedDevices {
								if let _ = pairedDevices[peripheral.prettyID] {
									previouslyPaired = true
								}
							}
						}
						
						if (!previouslyPaired) {
							passedPower = true
							//log.v ("didDiscover '\(id)': (\(peripheral.prettyID)): TX Power '\(powerData)' is OK")
						}
						else {
							log.w ("didDiscover '\(id)': (\(peripheral.prettyID)): TX Power '\(powerData)' is OK for pairing, but I have this in my paired list.  Do not include this device")
						}
					}
					else {
						log.i ("didDiscover '\(id)': (\(peripheral.prettyID)): TX Power '\(powerData)' is not for a pairable device.  Don't include this device")
					}
				}

				if (passedPower) {
					if let _ = mDeviceList[id] {
						var device = mDeviceList[id]!
						log.i ("didDiscover '\(id)': (\(peripheral.prettyID)): TX Power and Hash passed - Already found.  Update RSSI from '\(device.rssi)' to '\(RSSI.intValue)'")
						device.rssi = RSSI.intValue
						mDeviceList[id] = device
					}
					else {
						log.v ("didDiscover '\(id)': (\(peripheral.prettyID)): TX Power and Hash passed - First discovery.  Save and set RSSI to '\(RSSI.intValue)'")
						let device = DeviceStruct(RSSI.intValue, peripheral)
						mDeviceList[id] = device
					}
				}
			}
		}
		else {
			if let powerData = advertisementData[CBAdvertisementDataTxPowerLevelKey] {
				log.v ("didDiscover '\(id)': (\(peripheral.prettyID)): Non-pairing mode: powerData found: \(powerData as! Int)")
				if ((powerData as! Int) >= -1) {
					if let pairedDevices = globalPairedDevices {
						for pairedDeviceKey in Array(pairedDevices.keys) {
							if (pairedDeviceKey == peripheral.prettyID) {
								passedPower = true
								log.v ("didDiscover '\(id)': (\(peripheral.prettyID)): Passed Power")
								break
							}
							else {
								log.v ("didDiscover '\(id)': \(peripheral.prettyID) does not match key \(pairedDeviceKey)")
							}
						}
					}
				}
				else if (peripheral.name != nil) {
					if peripheral.name!.contains("Pike Simu") || peripheral.name!.contains("Galaxy Note10") {
						passedPower = true
						//log.v ("didDiscover '\(id)': (\(peripheral.prettyID)): Simulator, so OK")
					}
					else {
						log.w ("didDiscover '\(id)': (\(peripheral.prettyID)): TX Power '\(powerData)' - this device is in pairing mode, or not simulator (Name is '\(peripheral.name!)').  Don't include this device or check its service data hash")
					}
				}
				else {
					log.w ("didDiscover '\(id)': (\(peripheral.prettyID)): TX Power '\(powerData)' - this device is in pairing mode.  Don't include this device or check its service data hash")
				}
			}

			if (passedPower) {
				if let serviceData = advertisementData[CBAdvertisementDataServiceDataKey] {
					if let serviceDataDict = serviceData as? Dictionary<CBUUID, Data> {
						if let myData = serviceDataDict[biocorp_smartdot.scan_service] {
							if let pairedDevices = globalPairedDevices {
								for pairedDeviceKey in Array(pairedDevices.keys) {
									if let pairedDevice = pairedDevices[pairedDeviceKey] {
										passedHash = pairedDevice.advertisementHashCheck(myData)
										if (passedHash) {
											log.e ("Passed hash: \(pairedDeviceKey)")
											break
										}
									}
									else {
										log.e ("\(peripheral.prettyID) - Did not pass hash")
									}
								}
							}
						}
					}
				}
			}

			if ((passedHash == true) && (passedPower == true)) {
				DispatchQueue.main.async {
					log.v ("Discovered! \(peripheral.prettyID)")
					self.didDiscover?(peripheral.prettyID, peripheral, self.mPairing)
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
	func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
		if let error = error {
			log.e ("didDisconnectPeripheral - \(error.localizedDescription)")
		}
		else {
			log.v ("didDisconnectPeripheral")
		}
		
		DispatchQueue.main.async { self.didDisconnectPeripheral?(peripheral.prettyID, peripheral, self.mPairing) }
	}
}
