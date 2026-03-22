//
//  MainViewController.swift
//  CIFrameworkSampleApp
//
//  Created by Bill Johnson on 2/16/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit
import CICommonDeviceSDK
import AliveCorKitLite

typealias NamedToken = (profileID: String, token: Data)

class DeviceViewController: ciBaseViewController {
	
	var deviceType			: CIDeviceType	= .none
	
	@IBOutlet weak var pairButton				: UIBarButtonItem?
	@IBOutlet weak var unpairButton				: UIBarButtonItem?
	@IBOutlet weak var measureButton			: UIBarButtonItem?
	@IBOutlet weak var cancelButton				: UIBarButtonItem?
	@IBOutlet weak var statusLabel				: UILabel?
	
	@IBOutlet weak var tableView				: UITableView?
	
	internal enum DISType: Int {
		case manufacturingName		= 0
		case modelNumber			= 1
		case serialNumber			= 2
		case hwRevision				= 3
		case swRevision				= 4
		case fwRevision				= 5
		case batteryPercentage		= 6
		
		static let count: Int = {
			var max: Int = 0
			while let _ = DISType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .manufacturingName:	return ("Manufacturing Name")
			case .modelNumber:			return ("Model Number")
			case .serialNumber:			return ("Serial Number")
			case .hwRevision:			return ("Hardware Revision")
			case .swRevision:			return ("Software Revision")
			case .fwRevision:			return ("Firmware Revision")
			case .batteryPercentage:	return ("Battery Percentage")
			}
		}
	}
	
	internal enum WAScaleType: Int {
		case date				= 0
		case value				= 1
		
		static let count: Int = {
			var max: Int = 0
			while let _ = WAScaleType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .date:		return ("Date/Time")
			case .value:	return ("Weight")
			}
		}
	}

	
	internal var mAttributes				: String	= ""
	internal var mMeasurements				: String	= ""
	
	internal var mAttributeDictionary		: [ String : [ String : String ]]!
	internal var mMeasurementArray			: [[ String : String ]]!

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseAttributes(_ jsonString: String) -> [ String : [ String : String]] {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				let dictionary	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
				return (dictionary)
			}
			else {
				return ([ String: [ String : String]]())
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
			return ([ String : [ String : String]]())
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseMeasurements(_ jsonString: String) -> [[ String : String]] {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				let dictionary	= try JSONDecoder().decode([[ String : String ]].self, from: jsonData)
				return (dictionary)
			}
			else {
				return ([[ String : String]]())
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
			return ([[ String : String]]())
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mSectionTitleTranslate(_ title: String) -> String {
		if let attribute = CIAttributeKeys(rawValue: title) {
			return (attribute.title)
		}
		
		return  (title)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
		
		self.navigationItem.title						= deviceType.name
		self.tableView?.contentInsetAdjustmentBehavior	= .never
		
		self.tableView?.delegate	= self
		self.tableView?.dataSource	= self
		
		self.statusLabel?.backgroundColor	= UIColor(red: 0.0, green: 0.6, blue: 0.0, alpha: 1.0)
		self.statusLabel?.textColor			= .white
    }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		
		gblSDK?.iHealthAuthorizeSuccess = {
			log?.v ("You have authorized iHealth!")
		}
		
		gblSDK?.iHealthAuthorizeFailure = { error in
			log?.e ("You have not authorized iHealth.  Message is: '\(error)'")
			DispatchQueue.main.async {
				self.noActionAlert("iHealth not Authorized", message: "\(error)")
				self.pairButton?.isEnabled		= false
				self.unpairButton?.isEnabled	= false
				self.measureButton?.isEnabled	= false
				self.cancelButton?.isEnabled	= false
			}
		}
		
		gblSDK?.ready = { ready in
			gblBTOK = ready
			
			if (gblBTOK == false) {
				self.noActionAlert("Bluetooth not ready", message: "Bluetooth must be enabled to pair or take measruements") { (UIAlertAction) in
					self.navigationController?.popViewController(animated: true)
				}
			}
		}
		
		gblSDK?.progress = { type, progress in
			log?.v ("progress - \(type.name): \(progress.name)")
			self.statusLabel?.text	= "\(progress.name)"
		}
		
		gblSDK?.pairingFailure = { type, error in
			log?.e ("pairingFailure - \(type.name): \(error.name)")
			self.statusLabel?.text			= "\(error.name)"
			self.pairButton?.isEnabled		= true
			self.cancelButton?.isEnabled	= false
		}
		
		gblSDK?.pairingSuccess = { type, attributes in
			log?.v ("pairingSuccess - \(type.name): \(attributes)")
			self.mAttributes = attributes
			
			self.mAttributeDictionary	= self.mParseAttributes(attributes)

			if (type != .none) {
				Preferences.setAttributes(type, attributes: attributes)
				self.pairButton?.isEnabled				= false
				self.cancelButton?.isEnabled			= false
				self.unpairButton?.isEnabled			= true
				self.measureButton?.isEnabled			= true
			}
			else {
				log?.e ("Don't support '\(type.name)' yet!")
			}
			
			self.tableView?.reloadData()
			self.statusLabel?.text	= "\(CIProgressCode.idle.name)"
		}
		
		gblSDK?.measurementFailure = { type, error in
			log?.e ("measurementFailure - \(type.name): \(error.name)")
			self.statusLabel?.text			= "\(error.name)"
			self.measureButton?.isEnabled	= true
			if (self.deviceType != .ekg_alivecor) { self.unpairButton?.isEnabled	= true }
			self.cancelButton?.isEnabled	= false
		}
		
		//gblSDK?.measurementSuccess	= { type, measurements, finished in
		gblSDK?.measurementSuccess	= { type, measurements in
			//log?.v ("Neasurements: \(measurements)")
			self.mMeasurementSuccess(type, measurements)
		}

		if (deviceType == .ekg_alivecor) {
			mAttributeDictionary		= [ String : [ String : String ]]()
			var custom		= [ String : String ]()
			custom["deviceType"]	= ACKDeviceType.mobile.rawValue // ACKDeviceType.triangle.rawValue
			custom["leadsConfig"]	= String(format: "%d", ACKLeadsConfig.single.rawValue)
			custom["duration"]		= String(format: "%d", 30)
			custom["filterType"]	= String(format: "%d", ACKFilterType.enhanced.rawValue)
			custom["url"]			= "https://alivecor.azurewebsites.net/token"
			custom["bundleID"]		= "com.careinnovations.healthharmony"
			custom["partnerID"]		= "SpDLVCV4V1wOLdxYO9Bpcb0cqd90769k"
			custom["teamID"]		= "751c5e35-3364-4534-ac27-a79dc30eb5ba"
			custom["isDebug"]		= String(false)
			
			//gblSDK?.AliveCorAuthorize(url: "https://alivecor.azurewebsites.net/token", bundleID: "com.careinnovations.healthharmony", partnerID: "SpDLVCV4V1wOLdxYO9Bpcb0cqd90769k", teamID: "751c5e35-3364-4534-ac27-a79dc30eb5ba")

			
			mAttributeDictionary["custom"]	= custom
			
			do {
				let jsonData = try JSONEncoder().encode(mAttributeDictionary)
				if let jsonString = String(data: jsonData, encoding: .utf8) {
					mAttributes = jsonString
					log?.v ("'\(deviceType.name)' Attributes: \(mAttributes)")
				}
				else {
					log?.e ("Cannot encode attributes for '\(deviceType.name)' to string")
				}
			}
			catch {
				log?.e ("Cannot encode attributes for '\(deviceType.name)'")
			}
		}
		else {
			mAttributes = Preferences.getAttributes(deviceType)
		}

		if (deviceType == .ekg_alivecor) {
			self.pairButton?.isEnabled			= false
			self.unpairButton?.isEnabled		= false
			self.measureButton?.isEnabled		= true
		}
		else {
			if (mAttributes != "") {
				self.pairButton?.isEnabled		= false
				self.unpairButton?.isEnabled	= true
				self.measureButton?.isEnabled	= true

			}
			else {
				self.pairButton?.isEnabled		= true
				self.unpairButton?.isEnabled	= false
				self.measureButton?.isEnabled	= false
			}
		}
		
		self.cancelButton?.isEnabled			= false
		
		if (mAttributes != "") {
			mAttributeDictionary	= mParseAttributes(mAttributes)
		}
		
		self.tableView?.reloadData()
		self.statusLabel?.text	= "\(CIProgressCode.idle.name)"
		
		if (deviceType.iHealthCertRequired) {
			let filePath = Bundle.main.path(forResource: "com_careinnovations_CIFrameworkSampleApp_ios", ofType: "pem")!
			gblSDK?.iHealthAuthorize(filePath)
		}
	}

	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mMeasurementSuccess(_ type: CIDeviceType, _ measurements: String) {
		log?.v ("measurementSuccess - \(type.name): \(measurements)")
		self.measureButton?.isEnabled	= true
		if (deviceType != .ekg_alivecor) { self.unpairButton?.isEnabled	= true }
		self.cancelButton?.isEnabled	= false

		//self.mMeasurements		= measurements
		//self.mMeasurementArray	= self.mParseMeasurements(measurements)
		
		self.statusLabel?.text	= "\(CIProgressCode.idle.name)"		
		self.tableView?.reloadData()

	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
}

// MARK: Scale Buttons
extension DeviceViewController {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	@IBAction func pairButtonTapped() {
		pairButton?.isEnabled	= false
		cancelButton?.isEnabled	= true
		gblSDK?.pair(deviceType)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	@IBAction func unpairButtonTapped() {
		let alert = UIAlertController(title: "Confirm", message: "Are you sure you want to unpair \(deviceType.name)", preferredStyle: .alert)
		let yesAction = UIAlertAction(title: "Yes, do it!", style: .default) { (UIAlertAction) in
			Preferences.clearAttributes(self.deviceType)
			self.mAttributes.removeAll()
			self.mMeasurements.removeAll()
			
			self.pairButton?.isEnabled		= true
			self.unpairButton?.isEnabled	= false
			self.measureButton?.isEnabled	= false
			
			self.tableView?.reloadData()
			
			if (self.deviceType.bondRequired) {
				self.noActionAlert("Update Settings", message: "Be sure to remove the device from the list of paired devices in bluetooth settings before attempting to re-pair")
			}
		}
		let noAction = UIAlertAction(title: "Aww, heck no!", style: .cancel) { (UIAlertAction) in
			// Do nothing
		}

		alert.addAction(yesAction)
		alert.addAction(noAction)
		present(alert, animated: true, completion: nil)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	@IBAction func measureButtonTapped() {
		measureButton?.isEnabled	= false
		unpairButton?.isEnabled		= false
		cancelButton?.isEnabled		= true
		
		if (deviceType == .injection_biocorp_smartdot) {
			var indexDict	= [ String : Int ]()
			indexDict["injection_duid"]	= 0
			indexDict["error_duid"]		= 0
			indexDict["trace_duid"]		= 0
			indexDict["rtc_id"]			= 0
			
			do {
				let jsonData = try JSONEncoder().encode(indexDict)
				if let jsonString = String(data: jsonData, encoding: .utf8) {
					log?.v ("'\(deviceType.name)' Attributes: \(jsonString)")
					gblSDK?.measure(deviceType, attributes: self.mAttributes, indexes: jsonString, uom: CIUoM.Pound)
			}
				else {
					log?.e ("Cannot encode indexes for '\(deviceType.name)' to string - \(indexDict)")
					gblSDK?.measure(deviceType, attributes: self.mAttributes, indexes: "", uom: CIUoM.Pound)
				}
			}
			catch {
				log?.e ("Cannot encode indexes for '\(deviceType.name)' -> \(indexDict)")
				gblSDK?.measure(deviceType, attributes: self.mAttributes, indexes: "", uom: CIUoM.Pound)
			}
		}
		else {
			gblSDK?.measure(deviceType, attributes: self.mAttributes, indexes: "", uom: CIUoM.Pound)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	@IBAction func cancelButtonTapped() {
		gblSDK?.cancel()
	}
}

extension DeviceViewController: UITableViewDelegate, UITableViewDataSource {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func numberOfSections(in tableView: UITableView) -> Int {
		var sections	= 0
		
		if (mAttributes != "") {
			let keys = Array(mAttributeDictionary.keys).sorted()
			sections	= sections + keys.count
		}
		
		if (mMeasurements != "") {
			sections	= sections + mMeasurementArray.count
		}

		return (sections)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
		if (mAttributes != "") {
			let keys = Array(mAttributeDictionary.keys).sorted()
			if (section < keys.count) {
				let thisKey	= keys[section]
				return (self.mSectionTitleTranslate(thisKey))
			}
			else {
				return ("Measurement")
			}
		}
		else {
			return ("Measurement")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		if (mAttributes != "") {
			let attributeKeys = Array(mAttributeDictionary.keys).sorted()
			if (section < attributeKeys.count) {
				let thisKey = attributeKeys[section]
				if let rows = mAttributeDictionary[thisKey] { return (rows.count) }
				return (0)
			}
			else {
				let index = section - attributeKeys.count
				
				let thisMeasurement = mMeasurementArray[index]
				let measurementKeys = Array(thisMeasurement.keys).sorted()
				return (measurementKeys.count)
			}
		}
		else {
			let thisMeasurement = mMeasurementArray[section]
			let measurementKeys = Array(thisMeasurement.keys).sorted()
			return (measurementKeys.count)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as UITableViewCell
		cell.textLabel?.text		= String(format: "%d-%d", indexPath.section, indexPath.row)
		cell.detailTextLabel?.text	= String(format: "%d", indexPath.row)
		cell.accessoryType			= .none
		
		if (mAttributes != "") {
			let attributeKeys = Array(mAttributeDictionary.keys).sorted()
			
			if (indexPath.section < attributeKeys.count) {
				let thisKey = attributeKeys[indexPath.section]
				if let rows = mAttributeDictionary[thisKey] {
					let rowKeys = Array(rows.keys).sorted()
					
					let thisRow = rowKeys[indexPath.row]
					let detail	= rows[thisRow]
					
					cell.textLabel?.text		= thisRow
					cell.detailTextLabel?.text	= detail
				}
			}
			else {
				let index = indexPath.section - attributeKeys.count
				let thisMeasurement = mMeasurementArray[index]
				let measurementKeys = Array(thisMeasurement.keys).sorted()
				
				let thisMeasurementKey		= measurementKeys[indexPath.row]
				
				if (thisMeasurementKey == "Epoch") {
					cell.textLabel?.text			= "Date"
					if let epochString = thisMeasurement[thisMeasurementKey] {
						if let epoch = TimeInterval(epochString) {
							let date					= Date(timeIntervalSince1970: epoch)
							
							let stringFormatter			= DateFormatter()
							stringFormatter.dateFormat	= "M/dd/yy @ hh:mm:ss a"
							let prettyValue				= stringFormatter.string(from: date)
							
							cell.detailTextLabel?.text	= prettyValue
						}
						else {
							cell.detailTextLabel?.text	= "Error: \(epochString)"
						}
					}
					else {
						cell.detailTextLabel?.text		= "Error: No 'epoch' given"
					}
				}
				else {
					cell.textLabel?.text		= thisMeasurementKey
					cell.detailTextLabel?.text	= thisMeasurement[thisMeasurementKey]
				}
			}
		}
		else {
			let thisMeasurement = mMeasurementArray[indexPath.section]
			let measurementKeys = Array(thisMeasurement.keys).sorted()
			
			let thisMeasurementKey		= measurementKeys[indexPath.row]
			
			if (thisMeasurementKey == "Epoch") {
				cell.textLabel?.text			= "Date"
				if let epochString = thisMeasurement[thisMeasurementKey] {
					if let epoch = TimeInterval(epochString) {
						let date					= Date(timeIntervalSince1970: epoch)
						
						let stringFormatter			= DateFormatter()
						stringFormatter.dateFormat	= "M/dd/yy @ hh:mm:ss a"
						let prettyValue				= stringFormatter.string(from: date)
						
						cell.detailTextLabel?.text	= prettyValue
					}
					else {
						cell.detailTextLabel?.text	= "Error: \(epochString)"
					}
				}
				else {
					cell.detailTextLabel?.text		= "Error: No 'epoch' given"
				}
			}
			else {
				cell.textLabel?.text		= thisMeasurementKey
				cell.detailTextLabel?.text	= thisMeasurement[thisMeasurementKey]
			}
		}
						
		return (cell)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		tableView.deselectRow(at: indexPath, animated: true)		
	}

}
