//
//  CIDisplayBlock+CoreDataProperties.swift
//  
//
//  Created by Vikrant Raghu on 4/17/17.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIDisplayBlock {

    @NSManaged var details: String?
    @NSManaged var language: String?
    @NSManaged var pronounciation: String?
    @NSManaged var text: String?
    @NSManaged var ciAnswerSetForHigh: CIAnswerSet?
    @NSManaged var ciAnswerSetForLow: CIAnswerSet?
    @NSManaged var ciAnswerSetForMid: CIAnswerSet?
    @NSManaged var ciElementForString: CIElement?
    @NSManaged var ciElementForText: CIElement?
    @NSManaged var ciProtocol: CIProtocol?
    @NSManaged var ciSelectionChoice: CISelectionAnswerChoice?
    @NSManaged var ciLabelAfterValue: CIAnswerSet?

}
