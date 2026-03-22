//
//  Globals.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
public enum CIProgressCode: String, CaseIterable {
	case idle					= "idle"
	case connecting				= "connecting"
	case configuring			= "configuring"
	case receiving				= "receiving"
	case waiting				= "waiting"
	case cancelled				= "cancelled"
	case removing				= "removing"
	case removed				= "removed"
	case removeNotConnected		= "removeNotConnected"
	case removeNotFound			= "removeNotFound"

	public var name: String {
		get {
			switch (self) {
			case .idle					: return "Idle"
			case .connecting			: return "Connecting"
			case .configuring			: return "Configuring"
			case .receiving				: return "Receiving"
			case .waiting				: return "Waiting"
			case .cancelled				: return "Cancelled"
			case .removing				: return "Removing"
			case .removed				: return "Removed"
			case .removeNotConnected	: return "Remove Not Connected"
			case .removeNotFound		: return "Remove Not Found"
			}
		}
	}
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
public enum CIErrorCode: String, CaseIterable {
	case none								= "none"
	case initializationError				= "initializationError"
	case sdkNotInitialized					= "sdkNotInitialized"
	case peripheralNotSupported				= "peripheralNotSupported"
	case peripheralConfigError				= "peripheralConfigError"
	case peripheralTokenUnreadable			= "peripheralTokenUnreadable"
	case pairingAlreadyInProgress			= "pairingAlreadyInProgress"
	case measurementAlreadyInProgress		= "measurementAlreadyInProgress"
	case deviceTimedOut						= "deviceTimedOut"
	case bluetoothCommunicationError		= "bluetoothCommunicationError"
	case noMeasurement						= "noMeasurement"
	case cancelled							= "cancelled"
	case bluetoothNotReady					= "bluetoothNotReady"

	public var name: String {
		get {
			switch (self) {
			case .none							: return "None"
			case .initializationError			: return "Initialization Error"
			case .sdkNotInitialized				: return "SDK Not Initialized"
			case .peripheralNotSupported		: return "peripheralNotSupported"
			case .peripheralConfigError			: return "peripheralConfigError"
			case .peripheralTokenUnreadable		: return "peripheralTokenUnreadable"
			case .pairingAlreadyInProgress		: return "pairingAlreadyInProgress"
			case .measurementAlreadyInProgress	: return "measurementAlreadyInProgress"
			case .deviceTimedOut				: return "deviceTimedOut"
			case .bluetoothCommunicationError	: return "bluetoothCommunicationError"
			case .noMeasurement					: return "noMeasurement"
			case .cancelled						: return "cancelled"
			case .bluetoothNotReady				: return "bluetoothNotReady"
			}
		}
	}
}

var log							: Log!

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
extension CBPeripheral {
	var prettyID: String { return self.identifier.uuidString.uppercased() }
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
extension CBDescriptor {
	var prettyID: String { return self.uuid.uuidString.uppercased() }
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
extension CBService {
	var prettyID: String { return self.uuid.uuidString.uppercased() }
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
extension CBCharacteristic {
	var prettyID: String { return self.uuid.uuidString.uppercased() }
}

internal var globalPairedDevices		: [ String: biocorp_smartdot ]?
