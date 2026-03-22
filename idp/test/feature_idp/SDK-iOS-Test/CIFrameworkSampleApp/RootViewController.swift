//
//  RootViewController.swift
//  CIFrameworkSampleApp
//
//  Created by Joseph Bennett on 8/27/19.
//  Copyright © 2019 CareInnovations. All rights reserved.
//

import UIKit
import CICommonDeviceSDK

class RootViewController: ciBaseViewController {
	
	@IBOutlet internal weak var tableView		: UITableView?
	@IBOutlet internal weak var logoutButton	: UIBarButtonItem?
	
	internal var mSelectedType			: CIDeviceType	= .none
	internal var mMeasurementDevices	= [ String : [ String : CIDeviceType ] ]()
	internal var mMeasurementDeviceKeys	= [ String : [ String ] ]()
	internal var mMeasurementKeys		= [ String ]()

    override func viewDidLoad() {
        super.viewDidLoad()
		
		tableView?.delegate				= self
		tableView?.dataSource			= self
				
		self.navigationController?.navigationBar.isHidden	= false
		self.navigationItem.title							= "Device Chooser"
		
		//if #available(iOS 13.0, *) {
		//	self.navigationItem.scrollEdgeAppearance = self.navigationController?.navigationBar.standardAppearance
		//}

        // Do any additional setup after loading the view.
		
		var measurementDictionary	= [String : CIMeasurementType]()
		for type in CIMeasurementType.allCases {
			if (type != .none) {
				measurementDictionary[type.title]	= type
			}
		}
		
		mMeasurementKeys = measurementDictionary.keys.sorted()
		for measurementKey in mMeasurementKeys {
			if let type = measurementDictionary[measurementKey] {
				let devices = CIDeviceType.getDevicesOfMeasurementType(type.name)
				var deviceDictionary	= [String : CIDeviceType]()
				for device in devices {
					deviceDictionary[device.name] = device
				}
				
				var deviceKeys = Array(deviceDictionary.keys)
				deviceKeys.sort { (lhs: String, rhs: String) -> Bool in
					return lhs.lowercased() < rhs.lowercased()
				}
				
				mMeasurementDeviceKeys[measurementKey]	= deviceKeys
				mMeasurementDevices[measurementKey]		= deviceDictionary
			}
		}

    }

	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		
		gblSDK?.ready = { ready in
			gblBTOK = ready
			
			if (gblBTOK == false) {
				self.noActionAlert("Bluetooth not ready", message: "Bluetooth must be enabled to take measurements")
			}
		}
	}

    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
		if (segue.identifier == "deviceSegue") {
			let vc			= segue.destination as! DeviceViewController
			vc.deviceType	= mSelectedType
		}
				
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
}

// MARK: Internal
extension RootViewController {
	
	internal func mCheckSegue(_ segueIdentifier: String) {
		if (gblBTOK == true) {
			self.performSegue(withIdentifier: segueIdentifier, sender: self)
		}
		else {
			self.noActionAlert("Bluetooth not ready", message: "Bluetooth must be enabled to continue")
		}
	}
	
	@IBAction internal func logoutTapped() {
		self.navigationController?.popViewController(animated: true)
	}
}

// MARK: TableViewDelegate, TableViewDataSource
extension RootViewController: UITableViewDelegate, UITableViewDataSource {
	
	func numberOfSections(in tableView: UITableView) -> Int {
		return (mMeasurementKeys.count)
	}
	
	func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
		return (mMeasurementKeys[section])
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		let measurementKey = mMeasurementKeys[section]
		if let devices = mMeasurementDeviceKeys[measurementKey] {
			return devices.count
		}
		else {
			return 0
		}
	}
	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as UITableViewCell
		cell.textLabel?.text		= String(format: "%d-%d", indexPath.section, indexPath.row)
		cell.detailTextLabel?.text	= ""
		cell.accessoryType			= .disclosureIndicator

		let measurementKey = mMeasurementKeys[indexPath.section]
		if let deviceKeys = mMeasurementDeviceKeys[measurementKey] {
			let deviceKey = deviceKeys[indexPath.row]
			cell.textLabel?.text	= deviceKey
		}

		return (cell)
	}
	
	func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		tableView.deselectRow(at: indexPath, animated: true)
		
		let measurementKey = mMeasurementKeys[indexPath.section]
		if let deviceKeys = mMeasurementDeviceKeys[measurementKey] {
			let deviceKey = deviceKeys[indexPath.row]
			if let measurementDeviceDictionary = mMeasurementDevices[measurementKey] {
				if let device = measurementDeviceDictionary[deviceKey] {
					mSelectedType	= device
					self.mCheckSegue("deviceSegue")
				}
			}
		}
	}
}
