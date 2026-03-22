//
//  HomePersistenceManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 3/11/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation


class HomePersistenceManager: NSObject {
	
	func addCaringNote(caringNoteText: String) {
		
		MagicalRecord.saveWithBlockAndWait {
			
			(context) in

			let caringNote = CICaringNote.MR_createEntityInContext(context)
			caringNote!.text = caringNoteText
			
			let queue = self.caringNoteQueueInContext(context)
			queue.enqueueCaringNote(caringNote!)
		}
	}

	func retrieveCurrentCaringNote() -> String? {
		
		let queue = caringNoteQueueInContext(nil)
		return queue.currentCaringNote()?.text
	}

	func dismissCurrentCaringNote() -> String? {

		var nextCaringNoteText: String?
		
		MagicalRecord.saveWithBlockAndWait {
			
			(context) in
			
			let queue = self.caringNoteQueueInContext(context)
			let nextCaringNote = queue.dismissCurrentCaringNote()
			nextCaringNoteText = nextCaringNote?.text
		}
		
		return nextCaringNoteText
	}
	
	func retrievePatient() -> Patient? {
		
		var patient: Patient?
		
		if let connectionInfo = CIConnectionInfo.MR_findFirst() {
		
			if let patientDB = connectionInfo.patient {
				
				patient = Patient(patientDB: patientDB)
			}
		}
		
		return patient
	}
	
	func storePatient(patient: Patient) {

		var changed = false
		patient.save(&changed)
	}
	
	private func caringNoteQueueInContext(context: NSManagedObjectContext?) -> CICaringNotesQueue {
		
		var queue: CICaringNotesQueue!
		
		if let context = context {
			
			queue = CICaringNotesQueue.MR_findFirstInContext(context) ?? CICaringNotesQueue.MR_createEntityInContext(context)!
		}
		else {
			
			queue = CICaringNotesQueue.MR_findFirst() ?? CICaringNotesQueue.MR_createEntity()!
		}
		
		return queue
	}
}
