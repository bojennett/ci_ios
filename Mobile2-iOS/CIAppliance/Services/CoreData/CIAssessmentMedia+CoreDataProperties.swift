//
//  CIAssessmentMedia+CoreDataProperties.swift
//  
//
//  Created by Vikrant Raghu on 11/23/16.
//
//
//  Choose "Create NSManagedObject Subclass…" from the Core Data editor menu
//  to delete and recreate this implementation file for your updated model.
//

import Foundation
import CoreData

extension CIAssessmentMedia {

    @NSManaged var contentType: String?
    @NSManaged var identifier: String?
    @NSManaged var localURLPath: String?
    @NSManaged var mediaType: String?
    @NSManaged var originalFileName: String?
    @NSManaged var pendingPost: NSNumber?
    @NSManaged var questionID: String?
    @NSManaged var healthSessionElement: CIHealthSessionElement?
    @NSManaged var defaultSessionElement: CIDefaultSessionElement?

}
