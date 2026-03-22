//
//  CachedProtocol.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 12/23/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

struct CachedProtocol {
    
    let identifier: String
    let firstElementIdentifier: String?
    let elementsData: NSMutableOrderedSet?
    let eTag: String?
    let name:CIDisplayBlock?
}

extension CachedProtocol
{
    init(identifer:String, firstElementIdentifier:String?,elementsData:NSMutableOrderedSet,eTag:String?,name:CIDisplayBlock?)
    {
        self.identifier = identifer
        self.firstElementIdentifier = firstElementIdentifier
        self.elementsData = elementsData
        self.eTag = eTag
        self.name = name
    }
}