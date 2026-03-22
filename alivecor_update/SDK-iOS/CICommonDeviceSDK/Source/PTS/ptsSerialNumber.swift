//
//  ptsSerialNumber.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A Bennett on 1/29/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class ptsSerialNumber {
	var description			: String = ""
	var revisionNumber		: String = ""
	var radioVersion		: String = ""
	var macAddress			: String = ""

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mBuildStringBytes(_ data: Data, start: Int, length: Int) -> Data {
		var result		= Data()
		var termination			= false
		for i in start..<(start + length) {
			if (termination == false) {
				if (data[i] == 0x00) {	// Termination character
					termination = true
				}
				else {
					result.append(data[i])
				}
			}
		}

		return (result)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		description		= ""
		revisionNumber	= ""
		radioVersion	= ""
		macAddress		= ""
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func parse(_ response: Data) -> (Bool) {
		if (response.count < 92) { return (false) }

		var valid				= true
		let descriptionData		= mBuildStringBytes(response, start:  8, length: 31)
		let revisionNumberData	= mBuildStringBytes(response, start: 40, length: 15)
		let radioVersionData	= mBuildStringBytes(response, start: 56, length: 15)
		let macAddressData		= mBuildStringBytes(response, start: 72, length: 20)

		if let test = String(data: descriptionData, encoding: .utf8) { description = test }
		else {
			log.e ("Description bytes didn't result in a string: \(ciUtilities.hexStringFrom(descriptionData))")
			valid	= false
		}
		
		if let test = String(data: revisionNumberData, encoding: .utf8) { revisionNumber = test }
		else {
			log.e ("Revision # bytes didn't result in a string: \(ciUtilities.hexStringFrom(revisionNumberData))")
			valid	= false
		}

		if let test = String(data: radioVersionData, encoding: .utf8) { radioVersion = test }
		else {
			log.e ("Radio Version bytes didn't result in a string: \(ciUtilities.hexStringFrom(radioVersionData))")
			valid	= false
		}

		if let test = String(data: macAddressData, encoding: .utf8) { macAddress = test }
		else {
			log.e ("Revision # bytes didn't result in a string: \(ciUtilities.hexStringFrom(macAddressData))")
			valid	= false
		}

		return (valid)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func dump() {
		log.v ("Description:   \(description)\n")
		log.v ("Revision #:    \(revisionNumber)\n")
		log.v ("Radio Version: \(radioVersion)\n")
		log.v ("Mac Address:   \(macAddress)\n")
	}
}
