//
//  CollectionType+Functions.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/23/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation


protocol Groupable {
	func sameGroupAs(otherPerson: Self) -> Bool
}

extension CollectionType {
	
	typealias ItemType = Self.Generator.Element
	typealias Grouper = (ItemType, ItemType) -> Bool
	
	func groupBy(grouper: Grouper) -> [[ItemType]] {
		var result : Array<Array<ItemType>> = []
		
		var previousItem: ItemType?
		var group = [ItemType]()
		
		for item in self {
			// Current item will be the next item
			defer {previousItem = item}
			
			// Check if it's the first item
			guard let previous = previousItem else {
				group.append(item)
				continue
			}
			
			if grouper(previous, item) {
				// Item in the same group
				group.append(item)
			} else {
				// New group
				result.append(group)
				group = [ItemType]()
				group.append(item)
			}
		}
		
		if group.count > 0 {
			result.append(group)
		}
		
		return result
	}
	
}

extension CollectionType where Self.Generator.Element: Groupable {
	
	func group() -> [[Self.Generator.Element]] {
		return self.groupBy { $0.sameGroupAs($1) }
	}
	
}

extension CollectionType where Self.Generator.Element: Comparable {
	
	func uniquelyGroupBy(grouper: (Self.Generator.Element, Self.Generator.Element) -> Bool) -> [[Self.Generator.Element]] {
		let sorted = self.sort()
		return sorted.groupBy(grouper)
	}
	
}
