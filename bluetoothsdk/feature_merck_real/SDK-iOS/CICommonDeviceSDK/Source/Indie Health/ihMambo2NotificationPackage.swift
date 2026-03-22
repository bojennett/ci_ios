//
//  ihMambo2NotificationPackage.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/23/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class ihMambo2NotificationPackage {
	
	//--------------------------------------------------------------------------------
	//
	// Internal variables
	//
	//--------------------------------------------------------------------------------
	internal var mReceivedData				: Data?
	internal var mReceivedLengthExpected	: Int
	internal var mReceivedPackageCommand	: ihMamboUtilities.commands?
	internal var mReceivedHeader			: Data?
	
	internal var mSequenceNumber			: Int
	internal var mSequenceOK				: Bool
	
	//--------------------------------------------------------------------------------
	//
	// External variables
	//
	//--------------------------------------------------------------------------------
	var command: ihMamboUtilities.commands? {
		if let command = mReceivedPackageCommand {
			return command
		}
		
		return nil
	}
	
	var length: Int { return mReceivedLengthExpected }
	
	var data: Data? {
		if let data = mReceivedData {
			return data
		}
		
		return nil
	}
	
	var header: Data? {
		if let header = mReceivedHeader {
			return header
		}
		
		return nil
	}
	
	var package: Data? {
		if let data = mReceivedData {
			var package	= Data()
			if (mReceivedLengthExpected < data.count) {
				package	= data.subdata(in: Range(0...(mReceivedLengthExpected - 1)))
				//log.v ("Chop off extra data.  Now have \(package.count)")
			}
			else {
				package	= data
			}
			
			return package
		}
		
		return nil
	}
	
	var sequenceOK: Bool {
		return mSequenceOK
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		mReceivedLengthExpected		= 0
		mReceivedData				= Data()
		mReceivedHeader				= Data()
		mSequenceNumber				= 1
		mSequenceOK					= true
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func create(_ data: Data) {
		mReceivedHeader?.removeAll()
		mReceivedData?.removeAll()

		mReceivedHeader?.append(ihMamboUtilities.getPackageHeader(data))
		mReceivedData?.append(ihMamboUtilities.getPackageData(data))
		mReceivedLengthExpected	= Int(data[2])
		mReceivedPackageCommand = ihMamboUtilities.commands(rawValue: mReceivedData?[2] ?? 0x00)
		
		mSequenceNumber = 1
		mSequenceOK		= true
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func add(_ data: Data) {
		
		let currentSequenceNumber = Int(data[0])
		if (currentSequenceNumber == (mSequenceNumber + 1)) {
			mSequenceNumber = currentSequenceNumber
		}
		else {
			mSequenceOK = false
		}

		mReceivedData?.append(ihMamboUtilities.getPackageData(data))
	}
}
