//
//  Logging.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation

public class Log: NSObject {
	
	var verbose			: Bool		= true
	var debug			: Bool		= true
	var info			: Bool		= true
	var warning			: Bool		= true
	var error			: Bool		= true

	var v: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	var d: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	var i: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	var w: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	var e: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?

	public override init() {
		super.init()
	}
	
	public func v(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (verbose == true) { self.v?("\(value)", file, function, line) }
	}
	
	public func d(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (debug == true) { self.d?("\(value)", file, function, line) }
	}
	
	public func i(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (info == true) { self.i?("\(value)", file, function, line) }
	}
	
	public func w(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (warning == true) { self.w?("\(value)", file, function, line) }
	}
	
	public func e(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (error == true) { self.e?("\(value)", file, function, line) }
	}
	
}
