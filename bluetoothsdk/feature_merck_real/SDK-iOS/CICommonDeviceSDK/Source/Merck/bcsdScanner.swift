//
//  bcsdScanner.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/5/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class bcsdScanner: NSObject {
	
	internal var mDevice			: biocorp_smartdot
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
	var didConnect: ((_ peripheral: CBPeripheral)->())?
	var didFailToConnect: (()->())?
	var didDiscover: ((_ peripheral: CBPeripheral)->())?
	var didDisconnectPeripheral: (()->())?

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
				log.v ("id: \(id) -> RSSI = \(device.rssi)")
				if (mDeviceList[id]!.rssi > foundDevice.rssi) {
					foundDevice = device
				}
			}
		}
		
		if let peripheral = foundDevice.peripheral {
			DispatchQueue.main.async {
				self.didDiscover?(peripheral)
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
		mDevice		= biocorp_smartdot()
		mDeviceList	= [ String : DeviceStruct ]()
	}
	
	convenience init(_ device: biocorp_smartdot) {
		self.init()
		
		mDevice		= device
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func start(_ pairing: Bool) {
		log.v ("")
		mPairing				= pairing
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
	func scan() {
		log.v ("")
		if (mScanning == false) {
			mScanning = true
			if (mPairing) { mTimerInitialize() }
			
			var options	= [String : Any]()
			options[CBCentralManagerScanOptionAllowDuplicatesKey]		= true
			
			self.mCentralManager?.scanForPeripherals(withServices: [mDevice.scan_service], options: options)
			//self.mCentralManager?.scanForPeripherals(withServices: [mDevice.scan_service], options: nil)
		}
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
		if (mScanning == true) {
			if let timer = mTimer {
				timer.invalidate()
			}
			self.mCentralManager?.stopScan()
		}
		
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
		log.v ("\(peripheral.prettyID())")
		self.mCentralManager?.connect(peripheral, options: nil)
	}
	
	func disconnect(_ peripheral: CBPeripheral) {
		log.v ("\(peripheral.prettyID())")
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
		log.v ("didConnect")
		
		DispatchQueue.main.async { self.didConnect?(peripheral) }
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
			log.e ("didFailToConnect - \(error.localizedDescription)")
		}
		
		DispatchQueue.main.async { self.didFailToConnect?() }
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
	
		// The Biocorp device is utterly ridiculous and randomizes the mac address.  This is so completely dumb i can't believe
		// it's real.  However, some of the service data does not change.  The upper 16-bit can be used during pairing to find
		// the device.  This value, after pairing, changes every hour, so I'm not sure this will fully work.
		if let serviceData = advertisementData[CBAdvertisementDataServiceDataKey] {
			if let serviceDataDict = serviceData as? Dictionary<CBUUID, Data> {
				if let serviceData = serviceDataDict[mDevice.scan_service] {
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
						passedPower = true
					}
					else {
						log.w ("didDiscover '\(id)': TX Power '\(powerData)' is not OK.  Don't include this device or check its service data hash")
					}
				}

				if (passedPower) {
					if let _ = mDeviceList[id] {
						var device = mDeviceList[id]!
						log.w ("didDiscover '\(id)': TX Power and Hash passed - Already found.  Update RSSI from '\(device.rssi)' to '\(RSSI.intValue)'")
						device.rssi = RSSI.intValue
						mDeviceList[id] = device
					}
					else {
						log.v ("didDiscover '\(id)': TX Power and Hash passed - First discovery.  Save and set RSSI to '\(RSSI.intValue)'")
						let device = DeviceStruct(RSSI.intValue, peripheral)
						mDeviceList[id] = device
					}
				}
			}
		}
		else {
			if let powerData = advertisementData[CBAdvertisementDataTxPowerLevelKey] {
				if ((powerData as! Int) >= 0) {
					passedPower = true
				}
				else if (peripheral.name != nil) {
					if (peripheral.name!.contains("Pike Simu")) {
						passedPower = true
						log.v ("didDiscover '\(id)': Simulator, so OK")
					}
					else {
						log.w ("didDiscover '\(id)': TX Power '\(powerData)' is not OK, and not simulator (Name is '\(peripheral.name!)').  Don't include this device or check its service data hash")
					}
				}
				else {
					log.w ("didDiscover '\(id)': TX Power '\(powerData)' is not OK.  Don't include this device or check its service data hash")
				}
			}

			if (passedPower) {
				if let serviceData = advertisementData[CBAdvertisementDataServiceDataKey] {
					if let serviceDataDict = serviceData as? Dictionary<CBUUID, Data> {
						if let myData = serviceDataDict[mDevice.scan_service] {
							if (!mPairing) {
								if (bcsdUtilities.advertisementDataHashCheck(myData)) {
									passedHash = true
								}
								else {
									log.w ("didDiscover '\(id)': Does not match hash - don't include this device")
								}
							}
						}
					}
				}
			}

			if ((passedHash == true) && (passedPower == true)) {
				DispatchQueue.main.async {
					self.didDiscover?(peripheral)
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
		
		DispatchQueue.main.async { self.didDisconnectPeripheral?() }
	}
}
