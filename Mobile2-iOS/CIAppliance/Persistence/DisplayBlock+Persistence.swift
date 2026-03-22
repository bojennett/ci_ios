//
//  DisplayBlock+Persistence.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/29/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension DisplayBlock {

	init(persistentDisplayBlock: CIDisplayBlock) {

		text = persistentDisplayBlock.text!
		
		details = persistentDisplayBlock.details
		language = persistentDisplayBlock.language
		pronounciation = persistentDisplayBlock.pronounciation
	}
	
	func setupPersistentDisplayBlock(persistentDisplayBlock: CIDisplayBlock) {
		
		persistentDisplayBlock.text = text
		
		persistentDisplayBlock.details = details
		persistentDisplayBlock.language = language
		persistentDisplayBlock.pronounciation = pronounciation
	}
}
