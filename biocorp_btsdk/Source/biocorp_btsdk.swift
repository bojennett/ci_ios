//
//  CICommonDeviceSDK.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

public class biocorp_btsdk {
	public static let shared = biocorp_btsdk()

	internal var mPairedDevice		: biocorp_smartdot!
	
	internal var mScanner			: bcsdScanner

	// Public callbacks
	public var v: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var d: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var i: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var w: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var e: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	
	public var ready				: ((_ isReady: Bool)->())?
	
	public var progress				: ((_ uid: String, _ code: CIProgressCode)->())?
	
	public var pairingFailure		: ((_ uid: String, _ error: CIErrorCode)->())?
	public var pairingSuccess		: ((_ uid: String, _ deviceInfo: String, _ attributes: String, _ indexes: String)->())?
		
	public var injections			: ((_ uid: String, _ raw_data: String)->())?
	public var traces				: ((_ uid: String, _ raw_data: String)->())?
	public var errors				: ((_ uid: String, _ raw_data: String)->())?

	public var error				: ((_ uid: String, _ timeStamp: Int, _ eventCode: Int)->())?
	
	public var time_info			: ((_ uid: String, _ raw_data: String)->())?
	public var status				: ((_ uid: String, _ mounted: Bool)->())?

	public var battery				: ((_ uid: String, _ raw_data: String, _ charger_plugged: Bool, _ charging: Bool, _ low_battery: Bool, _ full_battery: Bool)->())?

	public var indexes				: ((_ uid: String, _ indexes: String)->())?
	
	public var easylog_status		: ((_ uid: String, _ raw_data: String)->())?
	public var connection_status	: ((_ uid: String, _ raw_data: String)->())?

	public var disconnected			: ((_ uid: String)->())?

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private func mCreateDevice(_ id: String, attributes: String, indexes: String) -> biocorp_smartdot {
		
		if (mPairedDevice != nil) {
			log.v ("I have a paired device currently, and you're trying to add one")
			
			if (id == mPairedDevice.identifier) {
				log.v ("The device your adding matches my paired device, use that")
				return mPairedDevice
			}
		}
		
		let device = biocorp_smartdot(id, attributes: attributes, indexes: indexes)
		
		device.progress				= { uid, progress in
			DispatchQueue.main.async {
				if (progress == .removeNotFound) {
					log?.v ("Told to remove a device that was not found.  Just remove from my list")
					globalPairedDevices?.removeValue(forKey: uid)
				}
				
				if (progress == .removeNotConnected) {
					log?.v ("Told to remove a device that was not connected.  Just remove from my list")
					globalPairedDevices?.removeValue(forKey: uid)
				}

				self.progress?(uid, progress)
			}
		}
		
		device.pairingSuccess		= { uid, deviceInfo, attributes, indexes in
			DispatchQueue.main.async { self.pairingSuccess?(uid, deviceInfo, attributes, indexes) }
		}
		
		device.pairingFailure		= { uid, error in
			DispatchQueue.main.async { self.pairingFailure?(uid, error) }
		}
		
		device.battery				= { uid, raw_data, charger_plugged, charging, low_battery, full_battery in
			DispatchQueue.main.async { self.battery?(uid, raw_data, charger_plugged, charging, low_battery, full_battery) }
		}
		
		device.error				= { uid, timeStamp, eventCode in
			DispatchQueue.main.async { self.error?(uid, timeStamp, eventCode) }
		}
		
		device.errors				= { uid, raw_data in
			DispatchQueue.main.async { self.errors?(uid, raw_data) }
		}
		
		device.traces				= { uid, raw_data in
			DispatchQueue.main.async { self.traces?(uid, raw_data) }
		}
		
		device.injections			= { uid, raw_data in
			DispatchQueue.main.async { self.injections?(uid, raw_data) }
		}
		
		device.time_info			= { uid, info in
			DispatchQueue.main.async {
				log?.v ("Sending time_info callback: '\(info)'")
				self.time_info?(uid, info)
			}
		}
		
		device.status				= { uid, mounted in
			DispatchQueue.main.async { self.status?(uid, mounted) }
		}
		
		device.indexes				= { uid, indexes in
			DispatchQueue.main.async { self.indexes?(uid, indexes)}
		}
		
		device.easylog_status		= { uid, raw_data in
			DispatchQueue.main.async { self.easylog_status?(uid, raw_data) }
		}
		
		device.connection_status	= { uid, raw_data in
			DispatchQueue.main.async { self.connection_status?(uid, raw_data) }
		}
		
		return (device)
	}
	
	public init() {
		log						= Log()
		globalPairedDevices		= [ String : biocorp_smartdot ]()
		
		self.mScanner			= bcsdScanner()
		
		log?.v	= { value, file, function, line in self.v?(value, file, function, line) }
		log?.d	= { value, file, function, line in self.d?(value, file, function, line) }
		log?.i	= { value, file, function, line in self.i?(value, file, function, line) }
		log?.w	= { value, file, function, line in self.w?(value, file, function, line) }
		log?.e	= { value, file, function, line in self.e?(value, file, function, line) }
		
		mScanner.ready = { ready in
			DispatchQueue.main.async {
				if (ready) {
					log?.v ("Bluetooth is ready to scan")
					
					if let pairedDevices = globalPairedDevices {
						if (pairedDevices.count > 0) {
							log?.v ("Bluetooth on: \(pairedDevices.count) devices to search for.  Start scanning")
							self.scan()
						}
						else {
							log?.v ("Bluetooth on: No paired devices to search for.  Not starting scanning")
						}
					}
				}
				else {
					log?.e ("Bluetooth is not ready to scan.  Remove any connected devices")
					if let globalPairedDevices {
						for (key, smartdot) in globalPairedDevices {
							if let peripheral = smartdot.peripheral, peripheral.state == .connected {
								log?.v (" *** Removing \(smartdot.peripheral.prettyID)")
								self.mScanner.disconnect(smartdot.peripheral)
							}
							else {
								log?.v (" *** cannot remove: '\(key)' already gone or does not exist")
								smartdot.cleanup()
							}
						}
					}
				}
			}
		}
		
		mScanner.didDiscover = { id, peripheral, pairing in
			DispatchQueue.main.async {
				if (pairing) {
					self.mPairedDevice?.didDiscover(peripheral)
					self.progress?(peripheral.prettyID, .connecting)
					self.mScanner.stop()
					self.mScanner.connect(peripheral)
				}
				else {
					if let device = globalPairedDevices?[id] {
						device.didDiscover(peripheral)
						self.progress?(peripheral.prettyID, .connecting)
						self.mScanner.connect(peripheral)
					}
				}
			}
		}
		
		mScanner.didConnect = { id, peripheral, pairing in
			DispatchQueue.main.async {
				if (pairing) {
					if let device = self.mPairedDevice {
						device.didConnect()
						peripheral.discoverServices(device.discover_services)
					}
				}
				else {
					if let device = globalPairedDevices?[id] {
						device.didConnect()
						peripheral.discoverServices(device.discover_services)
					}
				}
			}
		}
		
		mScanner.didFailToConnect = { id, pairing in
			DispatchQueue.main.async {
				if (pairing) {
					self.mPairedDevice?.didDisconnect()
					self.mPairedDevice = nil
				}
				else {
					if let device = globalPairedDevices?[id] {
						device.didDisconnect()
					}
				}
			}
		}
		
		mScanner.didDisconnectPeripheral = { id, peripheral, pairing in
			if (pairing) {
				if let device = self.mPairedDevice {
					log?.v ("scanner didDisconnect -> in pairing mode.")
					DispatchQueue.main.async {
						device.didDisconnect()
						self.disconnected?(id)
						if (id == self.mPairedDevice.mID) { self.mPairedDevice = nil }
					}
				}
				else {
					log?.e ("scanner didDisconnect -> in pairing mode, but not my pairing device.  Strange")
				}
			}
			else {
				if let device = globalPairedDevices?[id] {
					log?.e ("scanner didDisconnect -> disconnecting device \(id)")
					DispatchQueue.main.async {
						if device.removing { globalPairedDevices?.removeValue(forKey: id) }
						device.didDisconnect()
						device.receive()
						self.disconnected?(id)
					}
				}
				else {
					log?.e ("Can't find device \(id) to disconnect")
				}
			}
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Manage device ids & name pair in paired devices.
	//
	//--------------------------------------------------------------------------------
	@objc public func addPairedDevice(_ id: String, attributes: String, indexes: String) {
		DispatchQueue.main.async {
			if let devices = globalPairedDevices, let _ = devices[id] {
				log?.e ("Looks like you are adding a device with id \(id) that you've already added.  Not adding again")
			}
			else {
				log?.v ("Adding Paired Device: \(id) -> \(attributes) :: \(indexes)")
				globalPairedDevices?[id] = self.mCreateDevice(id, attributes: attributes, indexes: indexes)
			}
			
			log?.v ("Current Paired device list")
			if let devices = globalPairedDevices {
				log?.v ("    \(devices.keys)")
			}
		}
	}
	
	@objc public func removePairedDevice(_ id: String) {
		DispatchQueue.main.async {
			if let devices = globalPairedDevices, let device = devices[id] {
				log?.v ("Removing Paired Device: \(id)")
				device.reset()
			}
			else {
				log?.e ("Cannot find device with id '\(id)' to remove")
				self.progress?(id, .removeNotFound)
			}
		}
	}
	
	@objc public func clearPairedDevices() {
		DispatchQueue.main.async {
			log?.v ("Clearing all paired devices")
			globalPairedDevices?.removeAll()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	public func pair() {
		#if !targetEnvironment(simulator)
		DispatchQueue.main.async {
			let device	= self.mCreateDevice("", attributes: "", indexes: "")
			
			device.oktoDisconnect	= { uid, peripheral in
				if (peripheral.state == .connected) {
					DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
						self.mScanner.disconnect(peripheral)
					})
				}
			}
			
			self.mPairedDevice = device
			self.mPairedDevice.pair()
			if (!self.mScanner.scan(true)) {
				log?.e ("Cannot start scanning.  Either bluetooth is off or i'm already scanning")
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
	public func scan() {
		#if !targetEnvironment(simulator)
		DispatchQueue.main.async {
			if let pairedDevices = globalPairedDevices {
				for id in pairedDevices.keys {
					if let device = pairedDevices[id] {
						log?.v ("ID: \(id)")
						
						device.oktoDisconnect	= { uid, peripheral in
							if (peripheral.state == .connected) {
								DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
									self.mScanner.disconnect(peripheral)
								})
							}
						}
						
						device.receive()
					}
					else {
						log?.e ("Cannot find a device for '\(id)' to measure")
					}
				}
			}
			
			if (!self.mScanner.scan(false)) {
				log?.e ("Cannot start scanning.  Either bluetooth is off or i'm already scanning")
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
	public func stop() {
		DispatchQueue.main.async {
			self.mScanner.stop()
			
			if let device = self.mPairedDevice {
				if let peripheral = device.peripheral {
					self.mScanner.disconnect(peripheral)
				}
				else {
					self.pairingFailure?("", .cancelled)
				}
			}
			
			if let pairedDevices = globalPairedDevices {
				for key in pairedDevices.keys {
					if let device = pairedDevices[key] {
						if let peripheral = device.peripheral {
							self.mScanner.disconnect(peripheral)
						}
					}
				}
			}
		}
	}
}

extension biocorp_btsdk {

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	public func version() -> String {
		let version = Bundle(for: type(of: self)).object(forInfoDictionaryKey: "CFBundleShortVersionString") as! String
		let build	= Bundle(for: type(of: self)).object(forInfoDictionaryKey: kCFBundleVersionKey as String) as! String
		
		return version == build ? "\(version)" : "\(version).(\(build))"
	}
}

