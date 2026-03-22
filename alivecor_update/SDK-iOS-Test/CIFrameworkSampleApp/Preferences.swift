//
//  Preferences.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/27/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CICommonDeviceSDK

class Preferences {
	
	//
	// Clear all values
	//
	class func clearAll() {
		for thisType in CIDeviceType.allCases { clearAttributes(thisType) }
	}
	
	//
	// Subroutines to do the actual preferences class work
	//
	fileprivate class func clearStringKey(_ key: String) {
		UserDefaults.standard.removeObject(forKey: key)
		UserDefaults.standard.synchronize()
	}
	
	fileprivate class func setStringKey(_ key: String, _ value: String) {
		UserDefaults.standard.set(value, forKey: key)
		UserDefaults.standard.synchronize()
	}
	
	fileprivate class func getStringKey(_ key: String) -> String {
		if (UserDefaults.standard.value(forKey: key) as? String) != nil {
			return (UserDefaults.standard.value(forKey: key) as! String)
		}
		else {
			return ("")
		}
	}
	
	class func clearAttributes(_ type: CIDeviceType) { clearStringKey(type.name) }
	class func setAttributes(_ type: CIDeviceType, attributes: String) { setStringKey(type.name, attributes) }
	class func getAttributes(_ type: CIDeviceType) -> String { return getStringKey(type.name) }

}
