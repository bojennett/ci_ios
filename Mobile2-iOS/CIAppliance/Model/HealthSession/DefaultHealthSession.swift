//
//  DefaultHealthSession.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 11/18/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

struct DefaultHealthSession {
    
    let defaultSessionId: String
    
    let sessionName: String?
    
}

extension DefaultHealthSession
{
    init(session:DefaultHealthSession)
    {
        defaultSessionId = session.defaultSessionId
        sessionName = session.sessionName
    }

}

extension DefaultHealthSession
{
    init?(networkResponse response: [String : AnyObject]) {
        
        guard let anIdentifier = response["Id"] as? String else {
            return nil
        }
        defaultSessionId = anIdentifier
        
        sessionName = response["Name"] as? String
        
    }

}