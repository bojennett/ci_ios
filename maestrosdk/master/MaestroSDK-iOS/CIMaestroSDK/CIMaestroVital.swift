//
//  CIMaestroVital.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 10/28/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation

public class CIMaestroVital {
	public var mName				: CIMaestroSDK.vitalType
	public var mSource				: String
	public var mUnit				: CIMaestroSDK.unit
	public var mValue				: Double
	public var mNoReadingRecorded	: Bool
		
	public init(_ name: CIMaestroSDK.vitalType, fromDevice source: String, withValue value: Double, inUnits unit: CIMaestroSDK.unit, isValid valid: Bool) {
		self.mName				= name
		self.mSource			= source
		self.mUnit				= unit
		self.mValue				= value
		self.mNoReadingRecorded	= !(valid)
	}
	
	//--------------------------------------------------------------------------------
	// Variable Name: dictionary
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	var dictionary: [ String : Any ] {
		var dict					= [ String : Any ]()
		dict["name"]				= mName.rawValue
		dict["source"]				= mSource
		dict["unit"]				= mUnit.rawValue
		dict["value"]				= mValue
		dict["isNoReadingRecorded"]	= mNoReadingRecorded

		return (dict)
	}
}
