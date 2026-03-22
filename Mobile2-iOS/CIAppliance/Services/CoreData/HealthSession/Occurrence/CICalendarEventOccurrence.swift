//
//  CICalendarEventOccurrence.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/5/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation
import CoreData


class CICalendarEventOccurrence: NSManagedObject {

//	override func awakeFromInsert() {
//		
//		super.awakeFromInsert()
//		
//		identifier = NSUUID().UUIDString
//		healthSessions = NSOrderedSet()
//	}
//	
//	var name: String? {
//		
//		return event?.name
//	}
//	
//	var scheduleTimeZone: String? {
//		
//		return event?.scheduleTimeZone
//	}
//	
//	var protocols: [CIProtocol] {
//		
//		return event?.protocols?.array as? [CIProtocol] ?? []
//	}
//	
//	func sessionForProtocolId(protocolId:String!) -> CIHealthSession? {
//		var result:CIHealthSession?
//		
//		for session in healthSessions! {
//			
//			if let session = session as? CIHealthSession {
//				
//				if session.protocolId == protocolId {
//					result = session
//				}
//			}
//		}
//		
//		return result
//	}
}
