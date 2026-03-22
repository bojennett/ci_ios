//
//  biocorp_smartdot.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class biocorp_smartdot: CICommonDevice {
	internal enum state {
		case idle
		case pair_start
		case pair_configure
		case pair_set_time
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_configure
		case measure_unlock
		case measure_error_events
		case measure_trace_events
		case measure_injections
		case measure_cancelled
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
	
	internal var mState						: state = .idle

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID { return CBUUID(string: "EF36") }
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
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
	override func getCharacteristicUUIDsFor(_ service: String) -> [ CBUUID ] {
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
			log.e ("Do not knkow service: \(service.uppercased())")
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
	internal func mCheckConfigured() {
		var nonConfigured: String = ""
		
		if (mConnectionService.configured == false)        { nonConfigured = "\(nonConfigured),Connection" }
		if (mSessionSeedService.configured == false)       { nonConfigured = "\(nonConfigured),Session Seed" }
		if (mPowerManagementService.configured == false)   { nonConfigured = "\(nonConfigured),Power Management" }
		if (mConfigurationService.configured == false)     { nonConfigured = "\(nonConfigured),Configuration" }
		if (mStatusService.configured == false)            { nonConfigured = "\(nonConfigured),Status" }
		if (mDeviceInformationService.configured == false) { nonConfigured = "\(nonConfigured),Device Infromation" }
		if (mTimeService.configured == false)              { nonConfigured = "\(nonConfigured),Time" }
		if (mTraceEventsService.configured == false)       { nonConfigured = "\(nonConfigured),Trace Event" }
		if (mErrorEventsService.configured == false)       { nonConfigured = "\(nonConfigured),Error Event" }
		if (mInjectionEventsService.configured == false)   { nonConfigured = "\(nonConfigured),Injection Event" }
		
		if (nonConfigured != "") {
			log?.v ("Not yet configured: \(nonConfigured.dropFirst())")
		}
		
		if (mConnectionService.configured &&
			mSessionSeedService.configured &&
			mPowerManagementService.configured &&
			mInjectionEventsService.configured &&
			mConfigurationService.configured &&
			mTraceEventsService.configured &&
			mErrorEventsService.configured &&
			mDeviceInformationService.configured &&
			mStatusService.configured &&
			mTimeService.configured) {
						
			switch (mState) {
			case .pair_configure:
				DispatchQueue.main.async {
					self.mState = .pair_set_time
					self.mTimeService.setTime()
				}
				
			case .pair_set_time			:
				if ((mConnectionService.timeVerified) && (mTimeService.haveOffset)) {
					log.v ("\(mState): Have received time verified status and have received the time offset.  Pairing done")
					self.mState = .pair_complete
					self.oktoDisconnect?(false)
				}
				else {
					if (mConnectionService.timeVerified == false) { log.w ("\(mState): Have not received time verified status.  Wait") }
					if (mTimeService.haveOffset == false) { log.w ("\(mState): Have not received time offset.  Wait") }
				}

			case .pair_complete: log.v ("\(mState): Already done pairing.  Ignore this")
			case .measure_configure:
				DispatchQueue.main.async {
					self.mState = .measure_unlock
					if (bcsdUtilities.rtcID == self.mConnectionService.rtcID) {
						self.mTimeService.unlock()	// Send the time offset
					}
					else {
						self.mTimeService.setTime()	// Reset the time offset because the device lost power
					}
				}
				
			case .measure_unlock:
				DispatchQueue.main.async {
					log.v ("All configured.  Get Error Events")
					self.mState = .measure_error_events
					self.progress?(.measuring)
					self.mErrorEventsService.getAll()
				}
				
			case .measure_error_events	: break
			case .measure_trace_events	: break
			case .measure_injections	: break
			default:
				log.e ("Do not know what to do in state \(mState)")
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
	override init() {
		super.init()

		mState						= .idle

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
		
		// Setup service callbacks
		mConnectionService.getSeed = {
			log.v ("mConnectionService: Need to get seed")
			DispatchQueue.main.async { self.mSessionSeedService.read() }
		}
		
		mSessionSeedService.receivedSeed = {
			log.v ("mSessionSeedService: Need to enable notifications for other services")
			
			DispatchQueue.main.async {
				self.mPowerManagementService.enableNotifications()
				self.mTraceEventsService.enableNotifications()
				self.mErrorEventsService.enableNotifications()
				self.mInjectionEventsService.enableNotifications()
				self.mStatusService.enableNotifications()
				self.mTimeService.enableNotifications()
				self.mDeviceInformationService.read()
			}
		}

		mErrorEventsService.complete = {
			if (self.mState == .measure_error_events) {
				DispatchQueue.main.async {
					log.v ("All error events received.  Get Trace events")
					self.mState = .measure_trace_events
					self.mTraceEventsService.getAll()
				}
			}
			else {
				log.w ("Got another 'complete' from the error events, but I've already started trace events.  Ignore")
			}
		}
		
		mTraceEventsService.complete = {
			if (self.mState == .measure_trace_events) {
				DispatchQueue.main.async {
					log.v ("All trace events received.  Get Injections")
					self.mState = .measure_injections
					self.mInjectionEventsService.getAll()
				}
			}
			else {
				log.w ("Got another 'complete' from the trace events, but I've already started injection events.  Ignore")
			}
		}
		
		mInjectionEventsService.complete = {
			log.v ("All measurements received.  Can disconnect")
			self.oktoDisconnect?(false)
		}
		
		mConnectionService.failed			= { self.oktoDisconnect?(false) }
		mSessionSeedService.failed			= { self.oktoDisconnect?(false) }
		mPowerManagementService.failed		= { self.oktoDisconnect?(false) }
		mInjectionEventsService.failed		= { self.oktoDisconnect?(false) }
		mErrorEventsService.failed			= { self.oktoDisconnect?(false) }
		mTraceEventsService.failed			= { self.oktoDisconnect?(false) }
		mConfigurationService.failed		= { self.oktoDisconnect?(false) }
		mDeviceInformationService.failed	= { self.oktoDisconnect?(false) }
		mStatusService.failed				= { self.oktoDisconnect?(false) }
		mTimeService.failed					= { self.oktoDisconnect?(false) }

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
		self.progress?(.searching)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func measure(_ attributes: String, indexes: String, uom: CIUoM) -> Bool {
		let _ = super.measure(attributes, indexes: indexes, uom: uom)
		
		log.v ("Checking key exists (from Attributes)")
		if let custom = pAttributes[CIAttributeKeys.custom.rawValue] {
			if let keyString = custom["key"] {
				bcsdUtilities.key = Data(hex: keyString)
			}
			else { return (false) }
		}
		else { return (false) }
		
		log.v ("Checking Registration ID exists (From Attributes)")
		if let connectionStatus = pAttributes["Connection Status"] {
			if let value = connectionStatus["Registration ID"] {
				bcsdUtilities.rID = value
			}
			else { return (false) }
		}
		else { return (false) }
		
		log.v ("Checking peripheralOffset exists")
		if let value = pIndexes["peripheral_offset"] {
			if (value == 0) {
				if let custom = pAttributes[CIAttributeKeys.custom.rawValue] {
					if let keyString = custom["peripheralOffset"], let value = Int(keyString) {
						bcsdUtilities.offset = value
					}
					else { return (false) }
				}
				else { return (false) }
			}
			else { bcsdUtilities.offset = value }
		}
		else {
			if let custom = pAttributes[CIAttributeKeys.custom.rawValue] {
				if let keyString = custom["peripheralOffset"], let value = Int(keyString) {
					bcsdUtilities.offset = value
				}
				else { return (false) }
			}
			else { return (false) }
		}
		bcsdUtilities.nextOffset = bcsdUtilities.offset	// Set the next to the current so we can tell if next changed

		log.v ("Checking rtc_id exists")
		if let value = pIndexes["rtc_id"] {
			log.v ("RTC ID: \(value)")
			bcsdUtilities.rtcID		= value
		}
		else {
			log.e ("RTC ID doesn't exist - exiting")
			return (false)
		}
		bcsdUtilities.nextRTCID	= bcsdUtilities.rtcID	// Set the next to the current so we can tell if next changed

		log.v ("Checking error_duid exists")
		if let value = pIndexes["error_duid"] {
			log.v ("Error Events DUID: \(value)")
			mErrorEventsService.currentDUID = value
		}
		else {
			log.e ("Error Events DUID doesn't exist - exiting")
			return (false)
		}

		log.v ("Checking trace_duid exists")
		if let value = pIndexes["trace_duid"] {
			log.v ("Trace Events DUID: \(value)")
			mTraceEventsService.currentDUID = value
		}
		else {
			log.e ("Trace Events DUID doesn't exist - exiting")
			return (false)
		}

		log.v ("Checking injection_duid exists")
		if let value = pIndexes["injection_duid"] {
			log.v ("Injection Events DUID: \(value)")
			mInjectionEventsService.currentDUID = value
		}
		else {
			log.e ("Injection Events DUID doesn't exist - exiting")
			return (false)
		}

		mState = .measure_start
		self.progress?(.searching)
		
		return (true)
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
		case .pair_start:
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .pair_configure,
			 .pair_set_time,
			 .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_configure,
			 .measure_unlock,
			 .measure_error_events,
			 .measure_trace_events,
			 .measure_injections,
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
		
		for characteristic in characteristics {
			log?.v ("UUID: \(characteristic.uuid.uuidString)")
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
				log.e ("Unknown: \(characteristic.prettyID())")
			}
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
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)
		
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
			self.progress?(.configuring)
			self.mState = .pair_configure
		case .pair_cancelled	: break
		case .measure_start		:
			self.progress?(.configuring)
			self.mState = .measure_configure
		case .measure_cancelled	: break
		default:
			log.e ("Nothing to report for state '\(mState)' on connection")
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
	override func didDisconnect() {
		super.didDisconnect()
		log.v ("State: \(mState)")
		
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

		switch (mState) {
		case .idle:					break
		case .pair_start,
			 .pair_configure:
			self.pairingFailure?(.initializationError)
		case .pair_set_time:
			self.pairingFailure?(.peripheralConfigError)
		case .pair_complete:
			var custom					= [ String : String ]()
			custom["identifier"]		= pIdentifier
			custom["key"]				= bcsdUtilities.key.hexValue
			custom["peripheralOffset"]	= "\(bcsdUtilities.offset)"

			pAttributes					= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.custom.rawValue]						= custom
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDeviceInformationService.getAttributes()
			pAttributes["Connection Status"]									= mConnectionService.getAttributes()
			pAttributes["Power Status"]											= mPowerManagementService.getAttributes()
			pAttributes["EasyLog Status"]										= mStatusService.getAttributes()

			if let jsonAttributesString = pEncodeAttributes(pAttributes) {
				self.pairingSuccess?(jsonAttributesString)
			}
			else {
				self.pairingFailure?(.peripheralTokenUnreadable)
			}
			
		case .pair_cancelled:	self.pairingFailure?(.cancelled)
		case .measure_start,
			 .measure_configure,
			 .measure_unlock,
			 .measure_error_events,
			 .measure_trace_events:
			var status = [ String : [ String : String ] ]()
			status["Connection Status"]			= mConnectionService.getAttributes()
			status["Power Status"]				= mPowerManagementService.getAttributes()
			status["EasyLog Status"]			= mStatusService.getAttributes()

			if let jsonStatusString = pEncodeAttributes(status) {
				if (jsonStatusString == "") { self.measurementFailure?(.noMeasurement) }
				else { self.measurementFailure?(.noMeasurement) }
			}
			else {
				self.measurementFailure?(.noMeasurement)
			}
			
		case .measure_injections:
			var measurement								= bcsdMeasurementResult()
						
			measurement.next_indexes.error_duid			= mErrorEventsService.currentDUID
			measurement.next_indexes.trace_duid			= mTraceEventsService.currentDUID
			measurement.next_indexes.injection_duid		= mInjectionEventsService.currentDUID
			measurement.next_indexes.rtc_id				= bcsdUtilities.nextRTCID
			measurement.next_indexes.peripheral_offset	= bcsdUtilities.nextOffset

			measurement.data.device_easylog_status		= mStatusService.rawData
			measurement.data.device_connection_status	= mConnectionService.rawData
			measurement.data.time_info					= mConnectionService.rawTimeInfo
			measurement.data.power_management			= mPowerManagementService.rawData
			measurement.data.injection_history			= mInjectionEventsService.rawData
			measurement.data.trace_history				= mTraceEventsService.rawData
			measurement.data.error_history 				= mErrorEventsService.rawData
			measurement.data.device_info				= mDeviceInformationService.rawDeviceInfo

			do {
				let jsonData = try JSONEncoder().encode(measurement)
				if let jsonString = String(data: jsonData, encoding: .utf8) {
					let cleanString = jsonString.replacingOccurrences(of: "\\", with: "")
					self.measurementSuccess?(cleanString, true)
				}
				else {
					log.e ("Cannot turn JSON data into string")
					self.measurementFailure?(.noMeasurement)
				}
			}
			catch {
				log.e ("Cannot encode JSON")
				self.measurementFailure?(.noMeasurement)
			}
			
		case .measure_cancelled: self.measurementFailure?(.cancelled)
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
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		//log.w ("\(characteristic.prettyID())")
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
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("\(characteristic.prettyID()): No data")
			self.oktoDisconnect?(false)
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		//log.w ("\(characteristic.prettyID())")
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
			log.e ("Unknown: \(characteristic.prettyID())")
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic, error: Error?) {
		if let error = error {
			log.e ("'\(characteristic.prettyID())': \(error.localizedDescription)")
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
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		
		self.mCheckConfigured()
	}
	
}
