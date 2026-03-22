//
//  NSDate+Format.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/5/16.
//  Copyright © 2016 Productive Edge. All rights reserved.
//

import Foundation

public extension NSDate {
	
	func toUtcString() -> String {
		let dateFormatter = NSDateFormatter()
		dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
		dateFormatter.timeZone = NSTimeZone(abbreviation: "UTC")

		return dateFormatter.stringFromDate(self)
	}
	
	static func dateFromUtc(input : String) -> NSDate? {
		let dateFormatter = NSDateFormatter()
		dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
		dateFormatter.timeZone = NSTimeZone(abbreviation: "UTC")
		
		return dateFormatter.dateFromString(input)
	}
    
    static func dateFromUtc2(input : String) -> NSDate? {
        let dateFormatter = NSDateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        dateFormatter.timeZone = NSTimeZone(abbreviation: "UTC")
        
        return dateFormatter.dateFromString(input)
    }
}