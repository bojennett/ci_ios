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
	
	internal var mSelectedTitle		: String		= ""
	internal var mSelectedType		: CIDeviceType	= .none
	
	internal enum SectionType: Int {
		case scale			= 0
		case bp_cuff		= 1
		case pulse_ox		= 2
		case glucose		= 3
		case activity		= 4
		case thermometer	= 5
		
		static let count: Int = {
			var max: Int = 0
			while let _ = SectionType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .scale:		return ("Scales")
			case .bp_cuff:		return ("Blood Pressure Cuffs")
			case .pulse_ox:		return ("Pulse Oximeters")
			case .glucose:		return ("Glucose Monitors")
			case .activity:		return ("Activity Trackers")
			case .thermometer:	return ("Thermometers")
			}
		}
	}

	internal enum ScaleType: Int {
		case wa_rpmscale100		= 0
		case ihealth_hs4		= 1
		
		static let count: Int = {
			var max: Int = 0
			while let _ = ScaleType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .wa_rpmscale100:	return ("WelchAllyn")
			case .ihealth_hs4:		return ("iHealth")
			}
		}

		var subtitle: String {
			switch self {
			case .wa_rpmscale100:	return ("RPM Scale 100")
			case .ihealth_hs4:		return ("HS4")
			}
		}

		var segue: String {
			switch self {
			case .wa_rpmscale100:	return ("deviceSegue")
			case .ihealth_hs4:		return ("deviceSegue")
			}
		}
		
		var type: CIDeviceType {
			switch self {
			case .wa_rpmscale100:	return .weightscale_welchallyn_rpmscale100
			case .ihealth_hs4:		return .weightscale_ihealth_hs4
			}
		}
	}

	internal enum BPCuffType: Int {
		case welchallyn_surebp	= 0
		case aandd_bp4			= 1
		
		static let count: Int = {
			var max: Int = 0
			while let _ = BPCuffType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .welchallyn_surebp:	return ("WelchAllyn")
			case .aandd_bp4:			return ("A&D")
			}
		}

		var subtitle: String {
			switch self {
			case .welchallyn_surebp:	return ("SureBP")
			case .aandd_bp4:			return ("BP4")
			}
		}

		var segue: String {
			switch self {
			case .welchallyn_surebp:	return ("deviceSegue")
			case .aandd_bp4:			return ("deviceSegue")
			}
		}
		
		var type: CIDeviceType {
			switch self {
			case .welchallyn_surebp:	return .bpcuff_welchallyn_surebp
			case .aandd_bp4:			return .bpcuff_and_bp4
			}
		}
	}

	internal enum PulseOxType: Int {
		case nonin_3230				= 0
		case ihealth_po3			= 1
		
		static let count: Int = {
			var max: Int = 0
			while let _ = PulseOxType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .nonin_3230:	return ("Nonin")
			case .ihealth_po3:	return ("iHealth")
			}
		}
	
		var subtitle: String {
			switch self {
			case .nonin_3230:	return ("3230")
			case .ihealth_po3:	return ("PO3")
			}
		}

		var segue: String {
			switch self {
			case .nonin_3230:	return ("deviceSegue")
			case .ihealth_po3:	return ("deviceSegue")
			}
		}
		
		var type: CIDeviceType {
			switch self {
			case .nonin_3230:	return .pulseox_nonin_3230
			case .ihealth_po3:	return .pulseox_ihealth_po3
			}
		}
	}

	internal enum GlucoseType: Int {
		case roche_accuchekguide		= 0
		case pts_ac1now					= 1
		
		static let count: Int = {
			var max: Int = 0
			while let _ = GlucoseType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .roche_accuchekguide:	return ("Roche")
			case .pts_ac1now:			return ("PTS Diagnostics")
			}
		}
	
		var subtitle: String {
			switch self {
			case .roche_accuchekguide:	return ("AccuChek Guide")
			case .pts_ac1now:			return ("AC1Now+")
			}
		}

		var segue: String {
			switch self {
			case .roche_accuchekguide:	return ("deviceSegue")
			case .pts_ac1now:			return ("deviceSegue")
			}
		}
		
		var type: CIDeviceType {
			switch self {
			case .roche_accuchekguide:	return .glucose_roche_accuchekguide
			case .pts_ac1now:			return .glucose_pts_ac1nowplus
			}
		}
	}
	
	internal enum ActivityType: Int {
		case indiehealth_mambo2		= 0
		
		static let count: Int = {
			var max: Int = 0
			while let _ = ActivityType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .indiehealth_mambo2:	return ("Indie Health")
			}
		}
	
		var subtitle: String {
			switch self {
			case .indiehealth_mambo2:	return ("Mambo 2")
			}
		}

		var segue: String {
			switch self {
			case .indiehealth_mambo2:	return ("deviceSegue")
			}
		}
		
		var type: CIDeviceType {
			switch self {
			case .indiehealth_mambo2:	return .activity_indiehealth_mambo2
			}
		}
	}

	internal enum ThermometerType: Int {
		case ihealth_ts28b		= 0
		
		static let count: Int = {
			var max: Int = 0
			while let _ = ThermometerType(rawValue: max) { max += 1 }
			return max
		}()
		
		var title: String {
			switch self {
			case .ihealth_ts28b:	return ("iHealth")
			}
		}
	
		var subtitle: String {
			switch self {
			case .ihealth_ts28b:	return ("TS28B")
			}
		}

		var segue: String {
			switch self {
			case .ihealth_ts28b:	return ("deviceSegue")
			}
		}
		
		var type: CIDeviceType {
			switch self {
			case .ihealth_ts28b:	return .thermometer_ihealth_ts28b
			}
		}
	}


    override func viewDidLoad() {
        super.viewDidLoad()
		
		tableView?.delegate				= self
		tableView?.dataSource			= self
		
		if (gblLoggedIn == true) {
			self.navigationItem.hidesBackButton	= true
			logoutButton?.isEnabled				= true
			logoutButton?.tintColor				= nil
			logoutButton?.title					= "Logout"
		}
		else {
			self.navigationItem.hidesBackButton	= false
			logoutButton?.isEnabled				= false
			logoutButton?.tintColor				= .clear
		}
		
		self.navigationController?.navigationBar.isHidden	= false
		self.navigationItem.title							= "Device Chooser"
		
		//if #available(iOS 13.0, *) {
		//	self.navigationItem.scrollEdgeAppearance = self.navigationController?.navigationBar.standardAppearance
		//}

        // Do any additional setup after loading the view.
    }
	    

    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
		if (segue.identifier == "deviceSegue") {
			let vc			= segue.destination as! DeviceViewController
			vc.navTitle		= mSelectedTitle
			vc.deviceType	= mSelectedType
		}
				
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
}

// MARK: Internal
extension RootViewController {
	
	@IBAction internal func logoutTapped() {
		self.navigationController?.popViewController(animated: true)
	}
}

// MARK: TableViewDelegate, TableViewDataSource
extension RootViewController: UITableViewDelegate, UITableViewDataSource {
	
	func numberOfSections(in tableView: UITableView) -> Int {
		return (SectionType.count)
	}
	
	func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
		if let enumSection = SectionType(rawValue: section) {
			return (enumSection.title)
		}
		else {
			return ("unknown: \(section)")
		}
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		if let enumSection = SectionType(rawValue: section) {
			switch (enumSection) {
			case .scale:		return ScaleType.count
			case .bp_cuff:		return BPCuffType.count
			case .pulse_ox:		return PulseOxType.count
			case .glucose:		return GlucoseType.count
			case .activity: 	return ActivityType.count
			case .thermometer:	return ThermometerType.count
			}
		}
		else {
			return (0)
		}
	}
	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as UITableViewCell
		cell.textLabel?.text	= String(format: "%d-%d", indexPath.section, indexPath.row)
		cell.accessoryType		= .none

		if let section = SectionType(rawValue: indexPath.section) {
			switch (section) {
			case .scale:
				if let row = ScaleType(rawValue: indexPath.row) {
					cell.textLabel?.text		= row.title
					cell.detailTextLabel?.text	= row.subtitle
					cell.accessoryType			= .disclosureIndicator
				}
			case .bp_cuff:
				if let row = BPCuffType(rawValue: indexPath.row) {
					cell.textLabel?.text		= row.title
					cell.detailTextLabel?.text	= row.subtitle
					cell.accessoryType			= .disclosureIndicator
				}
			case .pulse_ox:
				if let row = PulseOxType(rawValue: indexPath.row) {
					cell.textLabel?.text		= row.title
					cell.detailTextLabel?.text	= row.subtitle
					cell.accessoryType			= .disclosureIndicator
				}
			case .glucose:
				if let row = GlucoseType(rawValue: indexPath.row) {
					cell.textLabel?.text		= row.title
					cell.detailTextLabel?.text	= row.subtitle
					cell.accessoryType			= .disclosureIndicator
				}
			case .activity:
				if let row = ActivityType(rawValue: indexPath.row) {
					cell.textLabel?.text		= row.title
					cell.detailTextLabel?.text	= row.subtitle
					cell.accessoryType			= .disclosureIndicator
				}
			case .thermometer:
				if let row = ThermometerType(rawValue: indexPath.row) {
					cell.textLabel?.text		= row.title
					cell.detailTextLabel?.text	= row.subtitle
					cell.accessoryType			= .disclosureIndicator
				}
			}
			
		}

		return (cell)
	}
	
	func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		tableView.deselectRow(at: indexPath, animated: true)
		
		if let section = SectionType(rawValue: indexPath.section) {
			switch (section) {
			case .scale:
				if let row = ScaleType(rawValue: indexPath.row) {
					if (row.segue != "") {
						mSelectedTitle	= "\(row.title) \(row.subtitle)"
						mSelectedType	= row.type
						self.performSegue(withIdentifier: row.segue, sender: self)
					}
				}
			case .bp_cuff:
				if let row = BPCuffType(rawValue: indexPath.row) {
					if (row.segue != "") {
						mSelectedTitle	= "\(row.title) \(row.subtitle)"
						mSelectedType	= row.type
						self.performSegue(withIdentifier: row.segue, sender: self)
					}
				}
			case .pulse_ox:
				if let row = PulseOxType(rawValue: indexPath.row) {
					if (row.segue != "") {
						mSelectedTitle	= "\(row.title) \(row.subtitle)"
						mSelectedType	= row.type
						self.performSegue(withIdentifier: row.segue, sender: self)
					}
				}
			case .glucose:
				if let row = GlucoseType(rawValue: indexPath.row) {
					if (row.segue != "") {
						mSelectedTitle	= "\(row.title) \(row.subtitle)"
						mSelectedType	= row.type
						self.performSegue(withIdentifier: row.segue, sender: self)
					}
				}
			case .activity:
				if let row = ActivityType(rawValue: indexPath.row) {
					if (row.segue != "") {
						mSelectedTitle	= "\(row.title) \(row.subtitle)"
						mSelectedType	= row.type
						self.performSegue(withIdentifier: row.segue, sender: self)
					}
				}
			case .thermometer:
				if let row = ThermometerType(rawValue: indexPath.row) {
					if (row.segue != "") {
						mSelectedTitle	= "\(row.title) \(row.subtitle)"
						mSelectedType	= row.type
						self.performSegue(withIdentifier: row.segue, sender: self)
					}
				}
			}
		}
	}
}
