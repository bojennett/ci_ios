//
//  CICommonDeviceSDK.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation

public class CIDeviceSDK {
	public static let shared = CIDeviceSDK()

	internal var mBluetooth			: Bluetooth!
	internal var mBluetoothReady	: Bool = false


	public var weight: Double {
		get {
			return gblWeight
		}
		set {
			gblWeight = newValue
		}
	}

	public var height: Double {
		get {
			return gblHeight
		}
		set {
			gblHeight = newValue
		}
	}

	public var target: Double {
		get {
			return gblTarget
		}
		set {
			gblTarget = newValue
		}
	}

	public var targetState: CITargetState {
		get {
			return gblTargetState
		}
		set {
			gblTargetState	= newValue
		}
	}

	// Public callbacks
	public var v: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var d: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var i: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var w: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var e: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	
	public var iHealthAuthorizeSuccess	: (()->())?
	public var iHealthAuthorizeFailure	: ((_ error: String)->())?

	public var ready				: ((_ isReady: Bool)->())?
	
	public var progress				: ((_ type: CIDeviceType, _ code: CIProgressCode)->())?
	
	public var pairingFailure		: ((_ type: CIDeviceType, _ error: CIErrorCode)->())?
	public var pairingSuccess		: ((_ type: CIDeviceType, _ attributes: String)->())?
	
	public var measurementSuccess	: ((_ type: CIDeviceType, _ measurements: String)->())?
	public var measurementFailure	: ((_ type: CIDeviceType, _ errorCode: CIErrorCode)->())?
	
	public init() {
		log						= Log()
		mBluetooth				= Bluetooth()
		
		log?.v	= { value, file, function, line in self.v?(value, file, function, line) }
		log?.d	= { value, file, function, line in self.d?(value, file, function, line) }
		log?.i	= { value, file, function, line in self.i?(value, file, function, line) }
		log?.w	= { value, file, function, line in self.w?(value, file, function, line) }
		log?.e	= { value, file, function, line in self.e?(value, file, function, line) }
		
		mBluetooth.iHealthAuthorizeSuccess	= { self.iHealthAuthorizeSuccess?() }
		mBluetooth.iHealthAuthorizeFailure	= { error in self.iHealthAuthorizeFailure?(error) }

		mBluetooth.ready						= { ready in
			self.mBluetoothReady = ready
			self.ready?(ready)
		}
		
		mBluetooth.progress					= { type, progress in self.progress?(type, progress) }

		mBluetooth.pairingFailure			= { type, error in self.pairingFailure?(type, error) }
		mBluetooth.pairingSuccess			= { type, attributes in self.pairingSuccess?(type, attributes) }
		
		mBluetooth.measurementSuccess		= { type, measurements, finished in self.measurementSuccess?(type, measurements) }
		mBluetooth.measurementFailure		= { type, error in self.measurementFailure?(type, error) }
	}
		
	public func iHealthAuthorize(_ filePath: String) { mBluetooth.getiHealthAuthorization(filePath) }

	public func pair(_ deviceType: CIDeviceType) {
		if (mBluetoothReady) { mBluetooth.pair(deviceType) }
		else { self.pairingFailure?(deviceType, .bluetoothNotReady) }
	}
	
	public func measure(_ deviceType: CIDeviceType, attributes: String, indexes: String, uom: CIUoM) {
		if (mBluetoothReady) { mBluetooth.measure(deviceType, attributes: attributes, indexes: indexes, uom: uom) }
		else { self.measurementFailure?(deviceType, .bluetoothNotReady) }
	}
	
	public func cancel() { mBluetooth.cancel() }
		
}

extension CIDeviceSDK {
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
		
		return version == build ? "\(version)" : "\(version) (\(build))"
	}

}
