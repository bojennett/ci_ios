//
//  DataExtension.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 11/12/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation

extension Data {
	
	func base64URLEncodedString() -> String {
		return (self.base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: ""))
	}
	
}
