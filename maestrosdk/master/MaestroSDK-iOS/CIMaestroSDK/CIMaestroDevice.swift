//
//  CIMaestroDevice.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 10/28/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation
import UIKit

class CIMaestroDevice {
	var	mBatteryPercent		: Int
	var mModel				: String
	var mUniqueIdentifier	: String
	var mVersion			: String
	
	init(version: String, identifier: String) {
		self.mBatteryPercent	= Int(UIDevice.current.batteryLevel)
		self.mModel				= UIDevice.current.model
		self.mUniqueIdentifier	= identifier
		self.mVersion			= version
	}
	
	//--------------------------------------------------------------------------------
	// Variable Name: dictionary
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	var dictionary: [ String : Any ] {
		var dict	= [ String : Any ]()
		dict["batteryPercent"]		= mBatteryPercent
		dict["model"]				= mModel
		dict["uniqueIdentifier"]	= mUniqueIdentifier
		dict["version"]				= mVersion

		return (dict)
	}
}
