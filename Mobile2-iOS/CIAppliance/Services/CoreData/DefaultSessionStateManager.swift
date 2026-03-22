//
//  DefaultSessionStateManager.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 2/8/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

import Foundation

class DefaultHealthSessionStateManager: NSObject {
    
    static let sharedstateManager: DefaultHealthSessionStateManager = {
        let sharedstateManager = DefaultHealthSessionStateManager()
        return sharedstateManager
    }()
    
    override init() {
        
    }
    
    var started: String!
    var name: String!
    var identifier: String!
    var completed: String!
    var starttime: NSDate!
    var protocols:  [[String:AnyObject]]!
    
    func clearstate(){
        started = ""
        name = ""
        identifier = ""
        completed = ""
        starttime = nil
        protocols = nil
    }
}