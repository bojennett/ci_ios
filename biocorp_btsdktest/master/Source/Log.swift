//
//  Logging.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation

class Log {
	
	var verbose			: Bool		= true
	var debug			: Bool		= true
	var info			: Bool		= true
	var warning			: Bool		= true
	var error			: Bool		= true

	public init() {
	}
	
	fileprivate func _date() -> String {
		let d			= Date()
		let df			= DateFormatter()
		df.dateFormat	= "y-MM-dd HH:mm:ss.SSSS"
		return (df.string(from: d))
	}
	
	fileprivate func _location(_ file: String, _ function: String, line: Int) -> String {
		let fullNameArr	= file.components(separatedBy: "/") // Get rid of directory structure
		let fileArr		= fullNameArr.last?.components(separatedBy: ".") // Get rid of file extension
		let functionArr	= function.components(separatedBy: "(") // Get rid of function arguments
		return ("\(fileArr!.first!).\(functionArr.first!)():\(line)")
	}
	
	public func v(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (verbose == true) {
			let msg = "🔵 | V | \(self._date()) | \(self._location(file, function, line: line)) | \(value)"
			print(msg)
		}
	}
	
	public func d(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (debug == true) {
			let msg = "🟣 | D | \(self._date()) | \(self._location(file, function, line: line)) | \(value)"
			print(msg)
		}
	}
	
	public func i(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (info == true) {
			let msg = "🟢 | I | \(self._date()) | \(self._location(file, function, line: line)) | \(value)"
			print(msg)
		}
	}
	
	public func w(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (warning == true) {
			let msg = "🟠 | W | \(self._date()) | \(self._location(file, function, line: line)) | \(value)"
			print(msg)
		}
	}
	
	public func e(_ value: String, _ file: String = #file, _ function: String = #function, _ line: Int = #line) {
		if (error == true) {
			let msg = "🔴 | E | \(self._date()) | \(self._location(file, function, line: line)) | \(value)"
			print(msg)
		}
	}
	
}
