//
//  bcsd_serv_template.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/10/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class bcsd_serv_template: ci_obs_template {
	
	var failed		: (()->())?
	var complete	: (()->())?
	
	internal var pRawData		: [ bcsdRawDatum ]

	override init() {
		pRawData		= [ bcsdRawDatum ]()
		
		super.init()
	}

	var rawData: [ bcsdRawDatum ] { return pRawData }
	var currentDUID	: Int = 0

}
