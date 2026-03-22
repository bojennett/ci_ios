//
//  MainViewController.swift
//  CIFrameworkSampleApp
//
//  Created by Bill Johnson on 2/16/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit
import CICommonDeviceSDK
import CIMaestroSDK

typealias NamedToken = (profileID: String, token: Data)


class DeviceViewController: ciBaseViewController {
	
	var navTitle			: String		= ""
	var deviceType			: CIDeviceType	= .none
	
	@IBOutlet weak var pairButton				: UIBarButtonItem?
	@IBOutlet weak var unpairButton				: UIBarButtonItem?
	@IBOutlet weak var measureButton			: UIBarButtonItem?
	@IBOutlet weak var statusLabel				: UILabel?
	
	@IBOutlet weak var tableView				: UITableView?
	
	fileprivate enum DISType: Int {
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
	
	fileprivate enum WAScaleType: Int {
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

	
	//fileprivate var _parameters					: String	= ""
	fileprivate var _attributes					: String	= ""
	fileprivate var _measurements				: String	= ""
	
	fileprivate var _attributeDictionary		: [ String : [ String : String ]]!
	fileprivate var _measurementArray			: [[ String : String ]]!

	fileprivate func _parseAttributes(_ jsonString: String) -> [ String : [ String : String]] {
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
			print ("\(error.localizedDescription)")
			return ([ String : [ String : String]]())
		}
	}

	fileprivate func _parseMeasurements(_ jsonString: String) -> [[ String : String]] {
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
			print ("\(error.localizedDescription)")
			return ([[ String : String]]())
		}
	}
	
	fileprivate func _sectionTitleTranslate(_ title: String) -> String {
		switch (title) {
		case "BPS":	return ("Blood Pressure Service Features")
		case "BAS":	return ("Battery Service")
		case "DIS":	return ("Device Information Service")
		case "GLS": return ("Glucose Service")
		default: return (title)
		}
	}

    override func viewDidLoad() {
        super.viewDidLoad()
		
		self.navigationItem.title						= navTitle
		self.tableView?.contentInsetAdjustmentBehavior	= .never
		
		self.tableView?.delegate	= self
		self.tableView?.dataSource	= self
		
		self.statusLabel?.backgroundColor	= UIColor(red: 0.0, green: 0.6, blue: 0.0, alpha: 1.0)
		self.statusLabel?.textColor			= .white
    }
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		
		gblMaestroSDK.submitVitalSuccessful = {
			self.statusLabel?.text	= "Idle"
			self.noActionAlert("Vital Submitted Successfully", message: "")
		}
		
		gblMaestroSDK.submitVitalFailed = { error in
			self.statusLabel?.text	= "Idle"
			self.noActionAlert("Vital Submission Failed", message: error)
		}
		
		gblCommonDeviceSDK.progress = { type, progress in
			print ("progress - \(type.name): \(progress.name)")
			self.statusLabel?.text	= "\(progress.name)"
		}
		
		gblCommonDeviceSDK.pairingFailure = { type, error in
			print ("pairingFailure - \(type.name): \(error.name)")
			self.statusLabel?.text	= "\(error.name)"
		}
		
		gblCommonDeviceSDK.pairingSuccess = { type, attributes in
			print ("pairingSuccess - \(type.name): \(attributes)")
			self._attributes = attributes
			
			self._attributeDictionary	= self._parseAttributes(attributes)

			if (type != .none) {
				Preferences.setAttributes(type, attributes: attributes)
				self.pairButton?.isEnabled				= false
				self.unpairButton?.isEnabled			= true
				self.measureButton?.isEnabled			= true
			}
			else {
				print ("Don't support '\(type.name)' yet!")
			}
			
			self.tableView?.reloadData()
			self.statusLabel?.text	= "\(CIProgressCode.idle.name)"
		}
		
		gblCommonDeviceSDK.measurementFailure = { type, error in
			print ("measurementFailure - \(type.name): \(error.name)")
			self.statusLabel?.text	= "\(error.name)"
		}
		
		gblCommonDeviceSDK.measurementSuccess	= { type, measurements in
			print ("measurementSuccess - \(type.name): \(measurements)")
			
			self._measurements		= measurements
			self._measurementArray	= self._parseMeasurements(measurements)
			
			//print ("***** \(self._measurementArray)")
			
			if (gblLoggedIn) {
				if let thisMeasurement = self._measurementArray.last {
					var vitals	= [ CIMaestroVital ]()
					
					switch (type) {
					case .weightscale_welchallyn_rpmscale100:
						if let typeString = thisMeasurement["type"],
							let epochString = thisMeasurement["epoch"],
							let weightString = thisMeasurement["weight"],
							let unitsString = thisMeasurement["units"] {
							
							if let unit = CIMaestroSDK.unit(rawValue: unitsString), let measurementType = CIMaestroSDK.measurementType(rawValue: typeString) {
								if let weightValue = Double(weightString), let epochValue = Int(epochString) {
									self.statusLabel?.text	= "Uploading"
									vitals.append(CIMaestroVital(.Weight, fromDevice: type.name, withValue: weightValue, inUnits: unit, isValid: true))
									gblMaestroSDK.submitVital(type: measurementType, isFromDevice: true, atEpoch: epochValue, withVitals: vitals)
								}
								else {
									self.noActionAlert("Submission Error", message: "Couldn't convert weight and/or epoch values to numbers for submission")
								}
							}
							else {
								self.noActionAlert("Submission Error", message: "Don't understand units '\(unitsString)' and/or vital type '\(typeString)' for submission")
							}
							
						}
						else {
							self.noActionAlert("Submission Error", message: "Couldn't get one or more values")
						}
					case .bpcuff_welchallyn_surebp:
						//{"epoch":"1576697919","Diastolic":"84","type":"bloodpressure","Pulse Rate":"71","Systolic":"140"}]
						if let typeString = thisMeasurement["type"],
							let epochString = thisMeasurement["epoch"],
							let pulseRateString = thisMeasurement["Pulse Rate"],
							let systolicString = thisMeasurement["Systolic"],
							let diastolicString = thisMeasurement["Diastolic"] {
							
							if let measurementType = CIMaestroSDK.measurementType(rawValue: typeString) {
								if let epochValue = Int(epochString),
									let pulseRateValue = Int(pulseRateString),
									let systolicValue = Int(systolicString),
									let diastolicValue = Int(diastolicString) {
									self.statusLabel?.text = "Uploading"
									vitals.append(CIMaestroVital(.HeartRate, fromDevice: type.name, withValue: Double(pulseRateValue), inUnits: .BeatsPerMinute, isValid: true))
									vitals.append(CIMaestroVital(.Systolic, fromDevice: type.name, withValue: Double(systolicValue), inUnits: .MillimetresOfMercury, isValid: true))
									vitals.append(CIMaestroVital(.Diastolic, fromDevice: type.name, withValue: Double(diastolicValue), inUnits: .MillimetresOfMercury, isValid: true))
									gblMaestroSDK.submitVital(type: measurementType, isFromDevice: true, atEpoch: epochValue, withVitals: vitals)
								}
								else {
									self.noActionAlert("Submission Error", message: "Couldn't convert pulse rate '\(pulseRateString)' and/or epoch value '\(epochString)' and/or diastolic value '\(diastolicString)' and/or systolic value '\(systolicString)' to numbers for submission")
								}
							}
							else {
								self.noActionAlert("Submission Error", message: "Don't understand vital type '\(typeString)' for submission")
							}
						}
						else {
							self.noActionAlert("Submission Error", message: "Couldn't get one or more values")
						}

					case .bpcuff_and_bp4:
						//[{"Pulse Rate":"73","pulse_range":"within_range","epoch":"1576696297","Systolic":"128","Diastolic":"79","Mean Arterial":"93","type":"bloodpressure","units":"mmHg"}]
						if let typeString = thisMeasurement["type"],
							let rangeString = thisMeasurement["pulse_range"],
							let unitsString = thisMeasurement["units"],
							let epochString = thisMeasurement["epoch"],
							let pulseRateString = thisMeasurement["Pulse Rate"],
							let systolicString = thisMeasurement["Systolic"],
							let diastolicString = thisMeasurement["Diastolic"] {
							
							if (rangeString == "within_range ") {
								if let measurementType = CIMaestroSDK.measurementType(rawValue: typeString), let unitsType = CIMaestroSDK.unit(rawValue: unitsString) {
									if let epochValue = Int(epochString),
										let pulseRateValue = Int(pulseRateString),
										let systolicValue = Int(systolicString),
										let diastolicValue = Int(diastolicString) {
										self.statusLabel?.text = "Uploading"
										vitals.append(CIMaestroVital(.HeartRate, fromDevice: type.name, withValue: Double(pulseRateValue), inUnits: .BeatsPerMinute, isValid: true))
										vitals.append(CIMaestroVital(.Systolic, fromDevice: type.name, withValue: Double(systolicValue), inUnits: unitsType, isValid: true))
										vitals.append(CIMaestroVital(.Diastolic, fromDevice: type.name, withValue: Double(diastolicValue), inUnits: unitsType, isValid: true))
										gblMaestroSDK.submitVital(type: measurementType, isFromDevice: true, atEpoch: epochValue, withVitals: vitals)
									}
									else {
										self.noActionAlert("Submission Error", message: "Couldn't convert pulse rate '\(pulseRateString)' and/or epoch value '\(epochString)' and/or diastolic value '\(diastolicString)' and/or systolic value '\(systolicString)' to numbers for submission")
									}
								}
								else {
									self.noActionAlert("Submission Error", message: "Don't understand vital type '\(typeString)' for submission")
								}
							}
							else {
								self.noActionAlert("Will not submit", message: "Pulse of '\(pulseRateString)' not within acceptable range")
							}
						}
						else {
							self.noActionAlert("Submission Error", message: "Couldn't get one or more values")
						}
					case .pulseox_nonin_3230:
						if let typeString = thisMeasurement["type"],
							let epochString = thisMeasurement["epoch"],
							let heartRateString = thisMeasurement["Heart Rate"],
							let spo2String = thisMeasurement["SpO2"] {
							
							if let measurementType = CIMaestroSDK.measurementType(rawValue: typeString) {
								if let epochValue = Int(epochString), let heartRateValue = Int(heartRateString), let spo2Value = Int(spo2String) {
									self.statusLabel?.text	= "Uploading"
									vitals.append(CIMaestroVital(.HeartRate, fromDevice: type.name, withValue: Double(heartRateValue), inUnits: .BeatsPerMinute, isValid: true))
									vitals.append(CIMaestroVital(.OxygenSaturation, fromDevice: type.name, withValue: Double(spo2Value), inUnits: .Percent, isValid: true))
									gblMaestroSDK.submitVital(type: measurementType, isFromDevice: true, atEpoch: epochValue, withVitals: vitals)
								}
								else {
									self.noActionAlert("Submission Error", message: "Couldn't convert heart rate '\(heartRateString)' and/or epoch value '\(epochString)' and/or spo2Value '\(spo2String)' to numbers for submission")
								}
							}
							else {
								self.noActionAlert("Submission Error", message: "Don't understand vital type '\(typeString)' for submission")
							}
						}
						else {
							self.noActionAlert("Submission Error", message: "Couldn't get one or more values")
						}
					case .glucose_roche_accuchekguide:
						if let typeString = thisMeasurement["type"],
							let epochString = thisMeasurement["epoch"],
							let concenntrationString = thisMeasurement["concentration"],
							let unitsString = thisMeasurement["Glucose Concentration Units"] {
							
							if let measurementType = CIMaestroSDK.measurementType(rawValue: typeString) {
								if let epochValue = Int(epochString), let concentrationValue = Float(concenntrationString) {
									// Roche comes in as "kg/L".  Multiply by 1000 to get g/L, multiply again by 1000 to get mg/L, then divide by 10 to get mg/dL
									let concentration = concentrationValue * Float(1000.0 * 1000.0 / 10.0)
									
									self.statusLabel?.text	= "Uploading"
									vitals.append(CIMaestroVital(.Glucose, fromDevice: type.name, withValue: Double(concentration), inUnits: .MilligramsPerDecilitre, isValid: true))
									gblMaestroSDK.submitVital(type: measurementType, isFromDevice: true, atEpoch: epochValue, withVitals: vitals)
								}
								else {
									self.noActionAlert("Submission Error", message: "Couldn't convert concentration value '\(concenntrationString)' and/or epoch value '\(epochString)' to numbers for submission")
								}
							}
							else {
								self.noActionAlert("Submission Error", message: "Don't understand vital type '\(typeString)' for submission")
							}
						}
						else {
							self.noActionAlert("Submission Error", message: "Couldn't get one or more values")
						}
					case .pulseox_ihealth_po3:			self.noActionAlert("Can't do this type", message: type.name)
					case .weightscale_ihealth_hs4:		self.noActionAlert("Can't do this type", message: type.name)
					case .thermometer_ihealth_ts28b:	self.noActionAlert("Can't do this type", message: type.name)
					case .glucose_pts_ac1nowplus:		self.noActionAlert("Can't do this type", message: type.name)
					case .activity_indiehealth_mambo2:	self.noActionAlert("Can't do this type", message: type.name)
					case .none:							self.noActionAlert("Can't do this type", message: type.name)
					}
				}
			}
			else {
				self.statusLabel?.text	= "\(CIProgressCode.idle.name)"
			}
			
			self.tableView?.reloadData()
		}

		//_parameters = Preferences.getParameters(deviceType)
		_attributes = Preferences.getAttributes(deviceType)
		
		if (_attributes != "") {
			self.pairButton?.isEnabled			= false
			self.unpairButton?.isEnabled		= true
			self.measureButton?.isEnabled		= true

		}
		else {
			self.pairButton?.isEnabled			= true
			self.unpairButton?.isEnabled		= false
			self.measureButton?.isEnabled		= false
		}
		
		if (_attributes != "") {
			_attributeDictionary	= _parseAttributes(_attributes)
		}
		
		self.tableView?.reloadData()
		self.statusLabel?.text	= "\(CIProgressCode.idle.name)"
	}

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
}

// MARK: Scale Buttons
extension DeviceViewController {
	
	@IBAction func pairButtonTapped() {
		gblCommonDeviceSDK.pair(deviceType)
	}
	
	@IBAction func unpairButtonTapped() {
		let alert = UIAlertController(title: "Confirm", message: "Are you sure you want to unpair \(deviceType.name)", preferredStyle: .alert)
		let yesAction = UIAlertAction(title: "Yes, do it!", style: .default) { (UIAlertAction) in
			Preferences.clearAttributes(self.deviceType)
			self._attributes.removeAll()
			self._measurements.removeAll()
			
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

	@IBAction func measureButtonTapped() {
		if (deviceType == .glucose_pts_ac1nowplus) {
			let paragraphStyle = NSMutableParagraphStyle()
			paragraphStyle.alignment = NSTextAlignment.left

			let messageText = NSMutableAttributedString(
				string: "Have you pressed on the dock yet?\n\nPress on the dock (to hear the tones play) to make sure the device is advertising prior to continuing.\n\nWhen you hear the tones indicating it has started, tap 'OK', and then wait for a set of tones.\n\nOn this second set of tones, press on the dock again to initiate the measurement",
				attributes: [NSAttributedStringKey.paragraphStyle: paragraphStyle])
			
			let alert = UIAlertController(title: "Wait!", message: "", preferredStyle: .alert)
			alert.setValue(messageText, forKey: "attributedMessage")
			let okAction = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
				gblCommonDeviceSDK.measure(self.deviceType, attributes: self._attributes)
			}
			
			alert.addAction(okAction)
			present(alert, animated: true, completion: nil)
		}
		else {
			gblCommonDeviceSDK.measure(deviceType, attributes: self._attributes)
		}
	}
}

extension DeviceViewController: UITableViewDelegate, UITableViewDataSource {
	
	func numberOfSections(in tableView: UITableView) -> Int {
		var sections	= 0
		
		if (_attributes != "") {
			let keys = Array(_attributeDictionary.keys).sorted()
			sections	= sections + keys.count
			if (_measurements != "") {
				sections	= sections + _measurementArray.count
			}
		}

		return (sections)
	}
	
	func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
		let keys = Array(_attributeDictionary.keys).sorted()
		if (section < keys.count) {
			let thisKey	= keys[section]
			return (self._sectionTitleTranslate(thisKey))
		}
		else {
			return ("Measurement")
		}
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		let attributeKeys = Array(_attributeDictionary.keys).sorted()
		if (section < attributeKeys.count) {
			let thisKey = attributeKeys[section]
			if let rows = _attributeDictionary[thisKey] { return (rows.count) }
			return (0)
		}
		else {
			let index = section - attributeKeys.count
			
			let thisMeasurement = _measurementArray[index]
			let measurementKeys = Array(thisMeasurement.keys).sorted()
			return (measurementKeys.count)
		}
	}
	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as UITableViewCell
		cell.textLabel?.text		= String(format: "%d-%d", indexPath.section, indexPath.row)
		cell.detailTextLabel?.text	= String(format: "%d", indexPath.row)
		cell.accessoryType			= .none
		
		let attributeKeys = Array(_attributeDictionary.keys).sorted()
		
		if (indexPath.section < attributeKeys.count) {
			let thisKey = attributeKeys[indexPath.section]
			if let rows = _attributeDictionary[thisKey] {
				let rowKeys = Array(rows.keys).sorted()
				
				let thisRow = rowKeys[indexPath.row]
				let detail	= rows[thisRow]
				
				cell.textLabel?.text		= thisRow
				cell.detailTextLabel?.text	= detail
			}
		}
		else {
			let index = indexPath.section - attributeKeys.count
			let thisMeasurement = _measurementArray[index]
			let measurementKeys = Array(thisMeasurement.keys).sorted()
			
			let thisMeasurementKey		= measurementKeys[indexPath.row]
			
			if (thisMeasurementKey == "epoch") {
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
	
	func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		tableView.deselectRow(at: indexPath, animated: true)		
	}

}
