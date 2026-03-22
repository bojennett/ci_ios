//
//  CICaringNotesQueue.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 3/14/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation
import CoreData


class CICaringNotesQueue: NSManagedObject {

// Insert code here to add functionality to your managed object subclass
	
	func enqueueCaringNote(caringNote: CICaringNote) {
		
		addCaringNotesObject(caringNote)
	}

	func currentCaringNote() -> CICaringNote? {

		let caringNote = caringNotes?.firstObject as? CICaringNote
		return caringNote
	}

	func dismissCurrentCaringNote() -> CICaringNote? {

		if let caringNote = currentCaringNote() {
			
			removeCaringNotesObject(caringNote)
			caringNote.MR_deleteEntity()
		}
		
		return currentCaringNote()
	}
	
	//Unfortunately, the @NSManaged implementations for NSOrderedSet relationships don't work
//	@NSManaged func addCaringNotesObject(caringNote: CICaringNote)
//	@NSManaged func removeCaringNotesObject(caringNote: CICaringNote)
	
	private func addCaringNotesObject(caringNote: CICaringNote) {

		let tmpOrderedSet = mutableOrderedSetValueForKey("caringNotes").mutableCopy()
		let idx = tmpOrderedSet.count
		let indexes = NSIndexSet(index: idx)
		willChange(.Insertion, valuesAtIndexes: indexes, forKey: "caringNotes")
		tmpOrderedSet.addObject(caringNote)
		setPrimitiveValue(tmpOrderedSet, forKey: "caringNotes")
		didChange(.Insertion, valuesAtIndexes: indexes, forKey: "caringNotes")
	}
	
	private func removeCaringNotesObject(caringNote: CICaringNote) {
		
		let tmpOrderedSet = mutableOrderedSetValueForKey("caringNotes").mutableCopy()
		let idx = tmpOrderedSet.indexOfObject(caringNote)
		if idx != NSNotFound {
			
			let indexes = NSIndexSet(index: idx)
			willChange(.Removal, valuesAtIndexes: indexes, forKey: "caringNotes")
			tmpOrderedSet.removeObject(caringNote)
			setPrimitiveValue(tmpOrderedSet, forKey: "caringNotes")
			didChange(.Removal, valuesAtIndexes: indexes, forKey: "caringNotes")
		}
	}
}
