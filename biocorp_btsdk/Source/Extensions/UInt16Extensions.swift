//
//  UInt16Extensions.swift
//  biocorp_btsdk
//
//  Created by Joseph Bennett on 12/6/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

extension UInt16 {
	var leData16: Data {
		var data = Data()
		data.append(UInt8((self >> 0) & 0xff))
		data.append(UInt8((self >> 8) & 0xff))
		
		return (data)
	}
}
