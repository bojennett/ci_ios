//
//  Protocol+Persistence.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/25/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension Protocol {
	
	init(persistentProtocol: CIProtocol) {
		
		identifier = persistentProtocol.identifier!
		
		firstElementIdentifier = persistentProtocol.firstProtocolElementId
		
		if let persistentName = persistentProtocol.name {
			name = DisplayBlock(persistentDisplayBlock: persistentName)
		}
		else {
			name = nil
		}
		
		let persistentElements = persistentProtocol.protocolElements!.array as! [CIProtocolElement]
		elementsData = persistentElements.map{
            $0.toDictionary()
        }//subject of further improvement

		isPrivate = persistentProtocol.isPrivate?.boolValue
		eTag = persistentProtocol.eTag
	}
	
	func setupPersistentProtocol(persistentProtocol: CIProtocol, inContext context: NSManagedObjectContext) {

		persistentProtocol.identifier = identifier
		
		persistentProtocol.firstProtocolElementId = firstElementIdentifier
		
		/*
		Name
		*/
		if let name = name {

			let persistentName = CIDisplayBlock.MR_createEntityInContext(context)
			name.setupPersistentDisplayBlock(persistentName!)
			
			if let oldName = persistentProtocol.name {
				oldName.MR_deleteEntityInContext(context)
			}
			
			persistentProtocol.name = persistentName
		}
		
		/*
		Elements
		*/
		let persistentElements = elementsData.map {
			CIProtocolElement(fromDictionary: $0, context: context)
		}
		
		for oldElement in persistentProtocol.protocolElements! {
			oldElement.MR_deleteEntityInContext(context)
		}
		
		persistentProtocol.protocolElements = NSMutableOrderedSet(array: persistentElements)
		
		persistentProtocol.isPrivate = isPrivate
		persistentProtocol.eTag = eTag
	}
}
