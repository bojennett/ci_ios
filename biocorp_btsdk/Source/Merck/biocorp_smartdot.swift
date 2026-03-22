//
//
//  biocorp_smartdot.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class biocorp_smartdot: NSObject {
	var peripheral				: CBPeripheral!
	var identifier				: String	= "Unknown"

	var progress				: ((_ uid: String, _ progressCode: CIProgressCode)->())?
	
	var pairingFailure			: ((_ uid: String, _ errorCode: CIErrorCode)->())?
	var pairingSuccess			: ((_ uid: String, _ deviceInfo: String, _ attributes: String, _ indexes: String)->())?

	var oktoDisconnect			: ((_ uid: String, _ peripheral: CBPeripheral)->())?
		
	// Raw Data: [ timestamp_GL: Int, raw_data: String ]
	var injections: ((_ uid: String, _ raw_data: String)->())?
	var traces: ((_ uid: String, _ raw_data: String)->())?
	var errors: ((_ uid: String, _ raw_data: String)->())?

	// Raw Data: [ timestamp_GL: Int, rid: Int, rtc_id: Int, offset: Int ]
	var time_info: ((_ uid: String, _ raw_data: String)->())?
	
	// Raw Data: [ timestamp_GL: Int, raw_data: String ]
	var battery: ((_ uid: String, _ raw_data: String, _ charger_plugged: Bool, _ charging: Bool, _ low_battery: Bool, _ full_battery: Bool)->())?
	
	var indexes: ((_ uid: String, _ indexes: String)->())?
	
	var error: ((_ uid: String, _ timeStamp: Int, _ eventCode: Int)->())?
	
	var easylog_status			: ((_ uid: String, _ raw_data: String)->())?
	var connection_status		: ((_ uid: String, _ raw_data: String)->())?

	var status					: ((_ uid: String, _ mounted: Bool)->())?
	
	var removing				: Bool { return mRemoving }

	internal var mID			: String
	internal var mAttributes	: bcsdAttributes
	internal var mIndexes		: bcsdIndexes
	internal var mPairing		: Bool
	internal var mKey			: Data
	internal var mRemoving		: Bool

	internal enum state {
		case pair_start
		case pair_configure
		case pair_set_time
		case pair_cancelled
		case receive_start
		case receive_configure
		case receive_unlock
		case receive_enable
		case receive_waiting
	}
		
	internal var mConnectionService			: bcsdConnectionService!
	internal var mSessionSeedService		: bcsdSessionSeedService!
	internal var mPowerManagementService	: bcsdPowerManagementService!
	internal var mInjectionEventsService	: bcsdInjectionEventsService!
	internal var mConfigurationService		: bcsdConfigurationService!
	internal var mTraceEventsService		: bcsdTraceEventsService!
	internal var mErrorEventsService		: bcsdErrorEventsService!
	internal var mDeviceInformationService	: bcsdDeviceInformationService!
	internal var mStatusService				: bcsdStatusService!
	internal var mTimeService				: bcsdTimeService!
	
	internal var mState						: state = .receive_start

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mEncodeAttributes(_ attributes: [String : [ String : String ]]) -> String? {
		do {
			let jsonData = try JSONEncoder().encode(attributes)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			else { return nil }
		}
		catch { return nil }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mEncodeRawDataArray(_ raw_data: [ bcsdRawDatum ]) -> String {
		do {
			let jsonData = try JSONEncoder().encode(raw_data)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			else { return "[ ]" }
		}
		catch { return "[ ]" }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mEncodeTimeInfo(_ info: bcsdRawTimeDatum) -> String {
		do {
			let jsonData = try JSONEncoder().encode(info)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			else { return "" }
		}
		catch { return "" }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mEncodeIndexes(_ indexes: bcsdIndexes) -> String {
		do {
			let jsonData = try JSONEncoder().encode(indexes)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			else { return "" }
		}
		catch { return "" }
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	class var scan_service		: CBUUID { return CBUUID(string: "EF36") }
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	var discover_services	: [ CBUUID ] {
		return [ bcsdConnectionService.scan_service,
				 bcsdSessionSeedService.scan_service,
				 bcsdPowerManagementService.scan_service,
				 bcsdInjectionEventsService.scan_service,
				 bcsdConfigurationService.scan_service,
				 bcsdTraceEventsService.scan_service,
				 bcsdErrorEventsService.scan_service,
				 bcsdDeviceInformationService.scan_service,
				 bcsdStatusService.scan_service,
				 bcsdTimeService.scan_service]
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getCharacteristicUUIDsFor(_ service: String) -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		let serviceUUID = CBUUID(string: service)
		
		switch (serviceUUID) {
		case bcsdConnectionService.scan_service			: uuids.append(contentsOf: bcsdConnectionService.discover_characteristics())
		case bcsdSessionSeedService.scan_service		: uuids.append(contentsOf: bcsdSessionSeedService.discover_characteristics())
		case bcsdPowerManagementService.scan_service	: uuids.append(contentsOf: bcsdPowerManagementService.discover_characteristics())
		case bcsdInjectionEventsService.scan_service	: uuids.append(contentsOf: bcsdInjectionEventsService.discover_characteristics())
		case bcsdConfigurationService.scan_service		: uuids.append(contentsOf: bcsdConfigurationService.discover_characteristics())
		case bcsdTraceEventsService.scan_service		: uuids.append(contentsOf: bcsdTraceEventsService.discover_characteristics())
		case bcsdErrorEventsService.scan_service		: uuids.append(contentsOf: bcsdErrorEventsService.discover_characteristics())
		case bcsdDeviceInformationService.scan_service	: uuids.append(contentsOf: bcsdDeviceInformationService.discover_characteristics())
		case bcsdStatusService.scan_service				: uuids.append(contentsOf: bcsdStatusService.discover_characteristics())
		case bcsdTimeService.scan_service				: uuids.append(contentsOf: bcsdTimeService.discover_characteristics())
		default:
			log.e ("\(self.identifier): Do not knkow service: \(service.uppercased())")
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
	internal func mPairingDone() {
		mAttributes.rID						= mConnectionService.rID
		mAttributes.key						= mKey.hexValue
		
		mIndexes.offset						= mConnectionService.offset

		mPairing							= false	// Now that I'm done pairing, set the pairing flag to false

		log?.v ("I'm about to be done with pairing.  What have I set the indexes object's offset to: \(mIndexes.offset)")
		
		do {
			let attributeData	= try JSONEncoder().encode(mAttributes)
			let indexData		= try JSONEncoder().encode(mIndexes)
			let infoData		= try JSONEncoder().encode(mDeviceInformationService.deviceInfo)
			if let attributeString = String(data: attributeData, encoding: .utf8), let indexString = String(data: indexData, encoding: .utf8), let infoString = String(data: infoData, encoding: .utf8) {
				log?.v ("Pairing Done attributes of: \(attributeString)")
				log?.v ("Pairing Done info of: \(infoString)")
				log?.v ("Pairing Done indexes of: \(indexString)")
				self.mConnectionService.sendTimeInfo()
				self.pairingSuccess?(self.identifier, infoString, attributeString, indexString)
			}
			else {
				self.oktoDisconnect?(self.identifier, self.peripheral)	// Failed pairing
			}
		}
		catch {
			self.oktoDisconnect?(self.identifier, self.peripheral)	// Failed pairing
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCheckConfigured() {
		DispatchQueue.main.async {
			var nonConfigured: String = ""
			
			if (self.mConnectionService.configured == false)        { nonConfigured = "\(nonConfigured),Connection" }
			if (self.mSessionSeedService.configured == false)       { nonConfigured = "\(nonConfigured),Session Seed" }
			if (self.mPowerManagementService.configured == false)   { nonConfigured = "\(nonConfigured),Power Management" }
			if (self.mConfigurationService.configured == false)     { nonConfigured = "\(nonConfigured),Configuration" }
			if (self.mStatusService.configured == false)            { nonConfigured = "\(nonConfigured),Status" }
			if (self.mDeviceInformationService.configured == false) { nonConfigured = "\(nonConfigured),Device Information" }
			if (self.mTimeService.configured == false)              { nonConfigured = "\(nonConfigured),Time" }
			if (self.mTraceEventsService.configured == false)       {
				if (self.mTraceEventsService.discovered) {
					nonConfigured = "\(nonConfigured),Trace Event (discovered)"
				}
				else {
					nonConfigured = "\(nonConfigured),Trace Event (not discovered)"
				}
			}
			if (self.mErrorEventsService.configured == false)       {
				if (self.mErrorEventsService.discovered) {
					nonConfigured = "\(nonConfigured),Error Event (discovered)"
				}
				else {
					nonConfigured = "\(nonConfigured),Error Event (not discovered)"
				}
			}
			if (self.mInjectionEventsService.configured == false)   {
				if (self.mInjectionEventsService.discovered) {
					nonConfigured = "\(nonConfigured),Injection Event (discovered)"
				}
				else {
					nonConfigured = "\(nonConfigured),Injection Event (not discovered)"
				}
			}
			
			if (nonConfigured != "") {
				log?.v ("\(self.identifier): Not yet configured: \(nonConfigured.dropFirst())")
			}
			
			if (self.mConnectionService.configured &&
				self.mSessionSeedService.configured &&
				self.mPowerManagementService.configured &&
				self.mConfigurationService.configured &&
				self.mTraceEventsService.discovered &&
				self.mErrorEventsService.discovered &&
				self.mInjectionEventsService.discovered &&
				self.mDeviceInformationService.configured &&
				self.mStatusService.configured &&
				self.mTimeService.configured) {
				
				switch (self.mState) {
				case .pair_configure:
					DispatchQueue.main.async {
						self.mState = .pair_set_time
						self.mTimeService.setTime()
					}
					
				case .pair_set_time			:
					if ((self.mConnectionService.timeVerified) && (self.mTimeService.haveOffset) && (self.mConnectionService.haveOffset)) {
						log.v ("\(self.identifier): \(self.mState): Have received time verified status and have received the time offset.  Pairing done.  Enable traces, errors, and injections to flow")
						self.mPairingDone()
						self.mState		= .receive_enable
						self.mErrorEventsService.enableNotifications()
						self.mTraceEventsService.enableNotifications()
						self.mInjectionEventsService.enableNotifications()
					}
					else {
						if (self.mConnectionService.timeVerified == false) { log.w ("\(self.identifier): \(self.mState): Have not received time verified status.  Wait") }
						if (self.mTimeService.haveOffset == false) { log.w ("\(self.identifier): \(self.mState): Have not received time offset.  Wait") }
					}
					
				case .receive_configure:
					DispatchQueue.main.async {
						self.mState = .receive_unlock
						if (self.mConnectionService.lostPower) {
							log.v ("I think i've lost power, so I'm going to call setTime()")
							self.mTimeService.setTime()	// Reset the time offset because the device lost power
						}
						else {
							log.v ("Power is good, I can just unlock")
							self.mTimeService.unlock()	// Send the time offset
						}
					}
					
				case .receive_unlock:
					DispatchQueue.main.async {
						log.v ("\(self.identifier): Time verified or unlocked.  Enable traces, errors, and injections to flow")
						self.mState = .receive_enable
						self.mErrorEventsService.enableNotifications()
						self.mTraceEventsService.enableNotifications()
						self.mInjectionEventsService.enableNotifications()
					}
					
				case .receive_enable			:
					if (self.mTraceEventsService.configured && self.mErrorEventsService.configured && self.mInjectionEventsService.configured) {
						log.v ("All configured - running")
						DispatchQueue.main.async {
							self.progress?(self.identifier, .receiving)
							
							self.mErrorEventsService.getAll()
							self.mTraceEventsService.getAll()
							self.mInjectionEventsService.getAll()
							
							self.mState	= .receive_waiting
						}
					}
					
				case .receive_waiting			: break
				default:
					log.e ("\(self.identifier): Do not know what to do in state \(self.mState)")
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
	internal func mNotifyNewIndexes() {
		var indexes	= bcsdIndexes()
		indexes.error_duid		= mErrorEventsService.currentDUID
		indexes.trace_duid		= mTraceEventsService.currentDUID
		indexes.injection_duid	= mInjectionEventsService.currentDUID
		indexes.offset			= mConnectionService.offset
		indexes.rtc_id			= mConnectionService.rtc_id
		
		self.indexes?(self.identifier, mEncodeIndexes(indexes))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init(_ id: String, attributes: String, indexes: String) {
		mRemoving			= false
		
		var attributeStruct	= bcsdAttributes()
		var indexStruct		= bcsdIndexes()

		do {
			if let attributeData = attributes.data(using: .utf8) {
				attributeStruct	= try JSONDecoder().decode(bcsdAttributes.self, from: attributeData)
			}
			else {
				log.e ("Cannot decode attributes")
			}
		}
		catch {
			log.e ("Could not make attributes: \(error.localizedDescription)")
		}

		do {
			if let indexData = indexes.data(using: .utf8) {
				indexStruct = try JSONDecoder().decode(bcsdIndexes.self, from: indexData)
			}
		}
		catch {
			log.e ("Could not make indexes: \(error.localizedDescription)")
		}
		
		mID							= id
		mAttributes					= attributeStruct
		mIndexes					= indexStruct

		mPairing					= false
		mState						= .receive_start
		mKey						= Data()

		// Instantiate services
		mConnectionService			= bcsdConnectionService()
		mSessionSeedService			= bcsdSessionSeedService()
		mInjectionEventsService		= bcsdInjectionEventsService()
		mPowerManagementService		= bcsdPowerManagementService()
		mConfigurationService		= bcsdConfigurationService()
		mTraceEventsService			= bcsdTraceEventsService()
		mErrorEventsService			= bcsdErrorEventsService()
		mDeviceInformationService	= bcsdDeviceInformationService()
		mStatusService				= bcsdStatusService()
		mTimeService				= bcsdTimeService()
		
		super.init()
		
		mConnectionService.rID		= mAttributes.rID
		mConnectionService.offset	= mIndexes.offset
		mTimeService.offset			= mIndexes.offset
		mConnectionService.rtc_id	= mIndexes.rtc_id

		mErrorEventsService.currentDUID		= mIndexes.error_duid
		mTraceEventsService.currentDUID		= mIndexes.trace_duid
		mInjectionEventsService.currentDUID	= mIndexes.injection_duid
		
		mPowerManagementService.key		= Data(hex: mAttributes.key)
		mConfigurationService.key		= Data(hex: mAttributes.key)
		mTraceEventsService.key			= Data(hex: mAttributes.key)
		mErrorEventsService.key			= Data(hex: mAttributes.key)
		mInjectionEventsService.key		= Data(hex: mAttributes.key)
		mStatusService.key				= Data(hex: mAttributes.key)
		mTimeService.key				= Data(hex: mAttributes.key)
		mDeviceInformationService.key	= Data(hex: mAttributes.key)

		// Setup service callbacks
		mConnectionService.generateKey = {
			log.v ("mConnectionService: Pairing.  Need to send registration")
			DispatchQueue.main.async {
				if let key = bcsdUtilities.generateKey() {
					self.mKey							= key
					self.mPowerManagementService.key	= key
					self.mConfigurationService.key		= key
					self.mTraceEventsService.key		= key
					self.mErrorEventsService.key		= key
					self.mInjectionEventsService.key	= key
					self.mStatusService.key				= key
					self.mTimeService.key				= key
					self.mDeviceInformationService.key	= key

					self.mConnectionService?.sendRegistration(key)
				}
				else {
					log.e ("Cannot generate a security key")
					self.oktoDisconnect?(self.identifier, self.peripheral)
				}
			}
		}
		
		mConnectionService.getSeed = {
			log.v ("\(self.identifier): mConnectionService: Need to get seed")
			DispatchQueue.main.async { self.mSessionSeedService.read() }
		}
		
		mConnectionService.time_info = { info in
			self.time_info?(self.identifier, self.mEncodeTimeInfo(info))
			self.mNotifyNewIndexes()
		}
		
		mConnectionService.complete = { raw_data in
			DispatchQueue.main.async {
				self.connection_status?(self.identifier, self.mEncodeRawDataArray(raw_data))
				self.mConnectionService.waitEvent()
			}
		}
		
		mSessionSeedService.receivedSeed = { seed in
			log.v ("\(self.identifier): mSessionSeedService: Need to enable notifications for other services")
			
			DispatchQueue.main.async {
				self.mPowerManagementService.seed	= seed
				self.mConfigurationService.seed		= seed
				self.mTraceEventsService.seed		= seed
				self.mErrorEventsService.seed		= seed
				self.mInjectionEventsService.seed	= seed
				self.mStatusService.seed			= seed
				self.mTimeService.seed				= seed
				self.mDeviceInformationService.seed	= seed

				self.mPowerManagementService.enableNotifications()
				self.mStatusService.enableNotifications()
				self.mTimeService.enableNotifications()
				self.mDeviceInformationService.read()
				//self.mTraceEventsService.enableNotifications()		// Enabled after everything else configured
				//self.mErrorEventsService.enableNotifications()		// Enabled after everything else configured
				//self.mInjectionEventsService.enableNotifications()	// Enabled after everythign else configurede
			}
		}
		
		mPowerManagementService.battery = { raw_data, charger_plugged, charging, low_battery, full_battery in
			self.battery?(self.identifier, self.mEncodeRawDataArray(raw_data), charger_plugged, charging, low_battery, full_battery)
		}
		
		mErrorEventsService.error = { timeStamp, eventCode in
			DispatchQueue.main.async {
				self.error?(self.identifier, timeStamp, eventCode)
			}
		}

		mErrorEventsService.complete = { raw_data in
			DispatchQueue.main.async {
				if (raw_data.count > 0) {
					self.errors?(self.identifier, self.mEncodeRawDataArray(raw_data))
					self.mNotifyNewIndexes()
				}
				
				self.mErrorEventsService.waitEvent()
			}
		}
				
		mTraceEventsService.complete = { raw_data in
			DispatchQueue.main.async {
				if (raw_data.count > 0) {
					self.traces?(self.identifier, self.mEncodeRawDataArray(raw_data))
					self.mNotifyNewIndexes()
				}
				
				self.mTraceEventsService.waitEvent()
			}
			
		}
				
		mInjectionEventsService.complete = { raw_data in
			DispatchQueue.main.async {
				if (raw_data.count > 0) {
					self.injections?(self.identifier, self.mEncodeRawDataArray(raw_data))
					self.mNotifyNewIndexes()
				}
				
				self.mInjectionEventsService.waitEvent()
			}
		}
		
		mTimeService.receivedOffset			= { offset in
			self.mConnectionService.offset	= offset
			log?.v ("Time Service Received Offset: \(offset).  Connection Service offset better match because i just assigned it: \(self.mConnectionService.offset)" )
			self.mCheckConfigured()
		}
		
		mStatusService.status				= { mounted in
			DispatchQueue.main.async { self.status?(self.identifier, mounted) }
		}
		
		mStatusService.complete				= { raw_data in
			DispatchQueue.main.async {
				self.easylog_status?(self.identifier, self.mEncodeRawDataArray(raw_data))
				self.mStatusService.waitEvent()
			}
		}
		
		mConnectionService.failed			= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mSessionSeedService.failed			= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mPowerManagementService.failed		= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mInjectionEventsService.failed		= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mErrorEventsService.failed			= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mTraceEventsService.failed			= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mConfigurationService.failed		= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mDeviceInformationService.failed	= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mStatusService.failed				= { self.oktoDisconnect?(self.identifier, self.peripheral) }
		mTimeService.failed					= { self.oktoDisconnect?(self.identifier, self.peripheral) }

	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func advertisementHashCheck(_ data: Data) -> Bool {
		if (bcsdUtilities.advertisementDataHashCheck(data, key: Data(hex: mAttributes.key))) {
			return (true)
		}
		else {
			return (false)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func pair() {
		log.v ("")
		mPairing	= true
		mState		= .pair_start
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func cleanup() {
		mState = .receive_waiting
		self.didDisconnect()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func receive() {
		mPairing	= false
		
		if let test = peripheral {
			if (test.state == .connected) {
				log.v ("Already connected - don't need to go into a searching/receive state")
			}
			else {
				log.v ("Not connected - Set up to be in the receive state")
				mState	= .receive_start
			}
		}
		else {
			log.v ("Peripheral not found - Set up to be in the receive state")
			mState		= .receive_start
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDiscover(_ peripheral: CBPeripheral) {
		self.peripheral				= peripheral
		self.peripheral.delegate	= self
		
		identifier	= peripheral.prettyID
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didConnect() {
		mConnectionService.didConnect(peripheral, pairing: (mState == .pair_start))
		mSessionSeedService.didConnect(peripheral, pairing: (mState == .pair_start))
		mPowerManagementService.didConnect(peripheral, pairing: (mState == .pair_start))
		mInjectionEventsService.didConnect(peripheral, pairing: (mState == .pair_start))
		mConfigurationService.didConnect(peripheral, pairing: (mState == .pair_start))
		mTraceEventsService.didConnect(peripheral, pairing: (mState == .pair_start))
		mErrorEventsService.didConnect(peripheral, pairing: (mState == .pair_start))
		mDeviceInformationService.didConnect(peripheral, pairing: (mState == .pair_start))
		mStatusService.didConnect(peripheral, pairing: (mState == .pair_start))
		mTimeService.didConnect(peripheral, pairing: (mState == .pair_start))

		switch (mState) {
		case .pair_start		:
			self.progress?(self.identifier, .configuring)
			self.mState = .pair_configure
		case .pair_cancelled	: break
		case .receive_start		:
			self.progress?(self.identifier, .configuring)
			self.mState = .receive_configure
		default:
			log.e ("\(self.identifier): didConnect - Nothing to report for state '\(mState)' on connection")
		}
		
		self.mCheckConfigured()
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDisconnect() {
		log.v ("\(self.identifier): State: \(mState)")
		
		switch (mState) {
		//case .idle:					break
		case .pair_start,
			 .pair_configure:
			
			self.pairingFailure?(self.identifier, .initializationError)
		case .pair_set_time:
			self.pairingFailure?(self.identifier, .peripheralConfigError)
			
		case .pair_cancelled:	self.pairingFailure?(self.identifier, .cancelled)
		case .receive_start,
			 .receive_configure,
			 .receive_unlock,
			 .receive_enable,
			 .receive_waiting:
			break
		}
		
		mConnectionService.didDisconnect()
		mSessionSeedService.didDisconnect()
		mPowerManagementService.didDisconnect()
		mInjectionEventsService.didDisconnect()
		mConfigurationService.didDisconnect()
		mTraceEventsService.didDisconnect()
		mErrorEventsService.didDisconnect()
		mDeviceInformationService.didDisconnect()
		mStatusService.didDisconnect()
		mTimeService.didDisconnect()
		
		if (mRemoving) {
			self.progress?(self.identifier, .removed)
			mState = .pair_start
			mRemoving	= false
		}
		else {
			self.progress?(self.identifier, .idle)
			mState = .receive_start
		}
		
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: reset
	//--------------------------------------------------------------------------------
	//
	// Reset the device over BLE
	//
	//--------------------------------------------------------------------------------
	func reset() {
		if let test = peripheral {
			if (test.state == .connected) {
				mRemoving	= true
				log?.v ("Device \(self.mID) connected, Try to remove")
				self.progress?(self.mID, .removing)
				mConfigurationService.reset()
			}
			else {
				log?.e ("Device \(self.mID) is not connected, not calling reset")
				self.progress?(self.mID, .removeNotConnected)
			}
		}
		else {
			log?.e ("Device \(self.mID) does not exist, not calling reset")
			self.progress?(self.mID, .removeNotConnected)
		}
	}

}

extension biocorp_smartdot: CBPeripheralDelegate {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
		if let error = error {
			log.e ("\(self.identifier): didDiscoverServices: \(error.localizedDescription)")
			return
		}
		
		for service in peripheral.services ?? [] {
			log.v ("\(self.identifier): didDiscoverService: \(service.prettyID) -> \(service.uuid)")
			
			let char_uuids = getCharacteristicUUIDsFor(service.prettyID)
			peripheral.discoverCharacteristics(char_uuids, for: service)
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
			log.e ("\(self.identifier): didDiscoverCharacteristicsFor service \(service.prettyID): \(error.localizedDescription)")
			return
		}
		
		if let characteristics = service.characteristics {
			for characteristic in characteristics {
				//log?.v ("UUID: \(characteristic.uuid.uuidString)")
				if      bcsdConnectionService.hit(characteristic)			{ mConnectionService.didDiscoverCharacteristic(characteristic) }
				else if bcsdSessionSeedService.hit(characteristic)			{ mSessionSeedService.didDiscoverCharacteristic(characteristic) }
				else if bcsdPowerManagementService.hit(characteristic)		{ mPowerManagementService.didDiscoverCharacteristic(characteristic) }
				else if bcsdInjectionEventsService.hit(characteristic)		{ mInjectionEventsService.didDiscoverCharacteristic(characteristic) }
				else if bcsdConfigurationService.hit(characteristic)		{ mConfigurationService.didDiscoverCharacteristic(characteristic) }
				else if bcsdTraceEventsService.hit(characteristic)			{ mTraceEventsService.didDiscoverCharacteristic(characteristic) }
				else if bcsdErrorEventsService.hit(characteristic)			{ mErrorEventsService.didDiscoverCharacteristic(characteristic) }
				else if bcsdDeviceInformationService.hit(characteristic)	{ mDeviceInformationService.didDiscoverCharacteristic(characteristic) }
				else if bcsdStatusService.hit(characteristic)				{ mStatusService.didDiscoverCharacteristic(characteristic) }
				else if bcsdTimeService.hit(characteristic)					{ mTimeService.didDiscoverCharacteristic(characteristic)}
				else {
					log.e ("\(self.identifier): didDiscoverCharacteristicsFor service '\(service.prettyID)' - Unknown: \(characteristic.prettyID)")
				}
			}
			
			self.mCheckConfigured()
		}
		else {
			log.e ("\(self.identifier): Cannot find any characteristics for '\(service.prettyID)'")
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
		if let error = error {
			log.e ("\(self.identifier): didUpdateNotificationStateFor: '\(characteristic.prettyID)' - Error: \(error.localizedDescription)")
		}
		else {
			if let error = error {
				log.e ("\(self.identifier): didUpdateNotificationStateFor: '\(characteristic.prettyID)': \(error.localizedDescription)")
			}
			else {
				if      bcsdConnectionService.hit(characteristic)		{ mConnectionService.didUpdateNotificationState(characteristic) }
				else if bcsdSessionSeedService.hit(characteristic)		{ mSessionSeedService.didUpdateNotificationState(characteristic) }
				else if bcsdPowerManagementService.hit(characteristic)	{ mPowerManagementService.didUpdateNotificationState(characteristic) }
				else if bcsdInjectionEventsService.hit(characteristic)	{ mInjectionEventsService.didUpdateNotificationState(characteristic) }
				else if bcsdConfigurationService.hit(characteristic)	{ mConfigurationService.didUpdateNotificationState(characteristic) }
				else if bcsdTraceEventsService.hit(characteristic)		{ mTraceEventsService.didUpdateNotificationState(characteristic) }
				else if bcsdErrorEventsService.hit(characteristic)		{ mErrorEventsService.didUpdateNotificationState(characteristic) }
				else if bcsdStatusService.hit(characteristic)			{ mStatusService.didUpdateNotificationState(characteristic) }
				else if bcsdTimeService.hit(characteristic)				{ mTimeService.didUpdateNotificationState(characteristic) }
				else {
					log.e ("\(self.identifier): didUpdateNotificationState (unknown): \(characteristic.prettyID)")
				}
			}
			
			self.mCheckConfigured()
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
			log.e ("\(self.identifier): didUpdateValueFor descriptor \(descriptor.prettyID): ERROR - \(error.localizedDescription)")
			return
		}
		
		if let value = descriptor.value {
			log.v ("\(self.identifier): didUpdateValueFor descriptor \(descriptor.prettyID): \(value as? Data ?? Data())")
		}
		else {
			log.v ("\(self.identifier): didUpdateValueFor descriptor \(descriptor.prettyID): No data")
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
		log.v("\(self.identifier): didWriteValueFor descriptor \(descriptor.prettyID)")
		
		if let error = error {
			log.e ("\(self.identifier): didWriteValueFor descriptor \(descriptor.prettyID) Error: \(error.localizedDescription)")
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
		if let error = error {
			log.e ("didUpdateValueFor characteristic: '\(characteristic.prettyID)': ERROR - \(error.localizedDescription)")
		}
		else {
			//log.w ("\(characteristic.prettyID)")
			if let _ = characteristic.value {
				if      bcsdConnectionService.hit(characteristic)			{ mConnectionService.didUpdateValue(characteristic) }
				else if bcsdSessionSeedService.hit(characteristic)			{ mSessionSeedService.didUpdateValue(characteristic) }
				else if bcsdPowerManagementService.hit(characteristic)		{ mPowerManagementService.didUpdateValue(characteristic) }
				else if bcsdInjectionEventsService.hit(characteristic)		{ mInjectionEventsService.didUpdateValue(characteristic) }
				else if bcsdConfigurationService.hit(characteristic)		{ mConfigurationService.didUpdateValue(characteristic) }
				else if bcsdTraceEventsService.hit(characteristic)			{ mTraceEventsService.didUpdateValue(characteristic) }
				else if bcsdErrorEventsService.hit(characteristic)			{ mErrorEventsService.didUpdateValue(characteristic) }
				else if bcsdDeviceInformationService.hit(characteristic)	{ mDeviceInformationService.didUpdateValue(characteristic) }
				else if bcsdStatusService.hit(characteristic)				{ mStatusService.didUpdateValue(characteristic) }
				else if bcsdTimeService.hit(characteristic)					{ mTimeService.didUpdateValue(characteristic)}
				else {
					log.e ("\(self.identifier): didUpdateValueFor characteristic (unknown): \(characteristic.prettyID)")
				}
			}
			else {
				log.e ("\(self.identifier): \(characteristic.prettyID): No data")
				self.oktoDisconnect?(self.identifier, self.peripheral)
			}
			
			self.mCheckConfigured()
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
		if let error = error {
			log.e ("\(self.identifier): didWriteValueFor characteristic: '\(characteristic.prettyID)': ERROR - \(error.localizedDescription)")
		}
		else {
			//log.w ("\(characteristic.prettyID)")
			if      bcsdConnectionService.hit(characteristic)			{ mConnectionService.didWriteValue(characteristic) }
			else if bcsdSessionSeedService.hit(characteristic)			{ mSessionSeedService.didWriteValue(characteristic) }
			else if bcsdPowerManagementService.hit(characteristic)		{ mPowerManagementService.didWriteValue(characteristic) }
			else if bcsdInjectionEventsService.hit(characteristic)		{ mInjectionEventsService.didWriteValue(characteristic) }
			else if bcsdConfigurationService.hit(characteristic)		{ mConfigurationService.didWriteValue(characteristic) }
			else if bcsdTraceEventsService.hit(characteristic)			{ mTraceEventsService.didWriteValue(characteristic) }
			else if bcsdErrorEventsService.hit(characteristic)			{ mErrorEventsService.didWriteValue(characteristic) }
			else if bcsdDeviceInformationService.hit(characteristic)	{ mDeviceInformationService.didWriteValue(characteristic) }
			else if bcsdStatusService.hit(characteristic)				{ mStatusService.didWriteValue(characteristic) }
			else if bcsdTimeService.hit(characteristic)					{ mTimeService.didWriteValue(characteristic)}
			else {
				log.e ("\(self.identifier): didWriteValueFor characteristic (unknown): \(characteristic.prettyID)")
			}
			
			self.mCheckConfigured()
		}
	}
	
}
