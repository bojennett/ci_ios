//
//  CIDefaultSession+Persistence.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 11/18/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension DefaultHealthSession
{
    init(DefaultSession:CIDefaultSession)
    {
        defaultSessionId = DefaultSession.identifier!
        sessionName = DefaultSession.name
    }
    
    func setupPersistentCalendarEvent(session: CIDefaultSession) -> Void {
        
        session.name = sessionName
        session.identifier = defaultSessionId
    
    }


}