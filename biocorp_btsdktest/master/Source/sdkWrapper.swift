//
//  sdkWrapper.swift
//  CIbtsdktest
//
//  Created by Joseph Bennett on 12/7/22.
//  Copyright © 2022 CareInnovations. All rights reserved.
//

import Foundation
import biocorp_btsdk

class sdkWrapper: ObservableObject {
	
	internal var prefs			= Preferences()

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		attach()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func attach() {
		gblSDK?.indexes = { uid, indexes in
			log?.v ("indexes - '\(uid)': Indexes: \(indexes)")
			
			self.prefs.updateDeviceIndexes(uid, indexes)
			
			//self.indexes	= indexes
			//self.mParseIndexes(indexes)
		}
		
		gblSDK?.ready = { ready in
			/*
			gblBTOK = ready
			
			if (gblBTOK == false) {
				self.noActionAlert("Bluetooth not ready", message: "Bluetooth must be enabled to pair or take measruements") { (UIAlertAction) in
					self.navigationController?.popViewController(animated: true)
				}
			}
			 */
		}
								
		gblSDK?.battery = { uid, raw_data, charger_plugged, charging, low_battery, full_battery in
			log?.v ("battery - '\(uid)': \(raw_data), Plugged: \(charger_plugged), Charging: \(charging), Low: \(low_battery), Full: \(full_battery)")
		}
		
		gblSDK?.errors = { uid, raw_data in
			log?.v ("errors - '\(uid)': \(raw_data)")
		}

		gblSDK?.traces = { uid, raw_data in
			log?.v ("traces - '\(uid)': \(raw_data)")
		}

		gblSDK?.injections = { uid, raw_data in
			log?.v ("injections - '\(uid)': \(raw_data)")
		}
		
		gblSDK?.time_info = { uid, info in
			log?.v ("time_info - '\(uid)': Info: \(info)")
		}
		
		gblSDK?.disconnected = { uid in
			log?.v ("disconnected - '\(uid)")
		}

		gblSDK?.status = { uid, mounted in
			log?.v ("status - '\(uid)': Mounted = \(mounted)")
		}
		
		gblSDK?.connection_status = { uid, raw_data in
			log?.v ("connection_status - '\(uid)': \(raw_data)")
		}
		
		gblSDK?.easylog_status = { uid, raw_data in
			log?.v ("easylog_status - '\(uid)': \(raw_data)")
		}

	}
}
