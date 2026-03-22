//
//  Globals.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
public enum CIProgressCode: String, CaseIterable {
	case idle					= "idle"
	case searching				= "searching"
	case connecting				= "connecting"
	case configuring			= "configuring"
	case measuring				= "measuring"
	case wrongAddress			= "wrongAddress"
	case cancelled				= "cancelled"
	
	public var name: String {
		get {
			switch (self) {
			case .idle:			return "Idle"
			case .searching:	return "Searching"
			case .connecting:	return "Connecting"
			case .configuring:	return "Configuring"
			case .measuring:	return "Measuring"
			case .wrongAddress: return "Wrong Address"
			case .cancelled:	return "Cancelled"
			}
		}
	}
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
public enum CIErrorCode: String, CaseIterable {
	case none								= "none"
	case initializationError				= "initializationError"
	case sdkNotInitialized					= "sdkNotInitialized"
	case peripheralNotSupported				= "peripheralNotSupported"
	case peripheralConfigError				= "peripheralConfigError"
	case peripheralTokenUnreadable			= "peripheralTokenUnreadable"
	case pairingAlreadyInProgress			= "pairingAlreadyInProgress"
	case measurementAlreadyInProgress		= "measurementAlreadyInProgress"
	case deviceTimedOut						= "deviceTimedOut"
	case bluetoothCommunicationError		= "bluetoothCommunicationError"
	case noMeasurement						= "noMeasurement"
	case cancelled							= "cancelled"
	case bluetoothNotReady					= "bluetoothNotReady"

	public var name: String {
		get {
			switch (self) {
			case .none							: return "None"
			case .initializationError			: return "Initialization Error"
			case .sdkNotInitialized				: return "SDK Not Initialized"
			case .peripheralNotSupported		: return "peripheralNotSupported"
			case .peripheralConfigError			: return "peripheralConfigError"
			case .peripheralTokenUnreadable		: return "peripheralTokenUnreadable"
			case .pairingAlreadyInProgress		: return "pairingAlreadyInProgress"
			case .measurementAlreadyInProgress	: return "measurementAlreadyInProgress"
			case .deviceTimedOut				: return "deviceTimedOut"
			case .bluetoothCommunicationError	: return "bluetoothCommunicationError"
			case .noMeasurement					: return "noMeasurement"
			case .cancelled						: return "cancelled"
			case .bluetoothNotReady				: return "bluetoothNotReady"
			}
		}
	}
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
public enum CIMeasurementType: String, CaseIterable  {
	case none
	case weight
	case bloodpressure
	case oxygensaturation
	case bloodglucose
	case pedometer
	case thermometer
	case hemoglobin
	case ekg
	case spirometer
	
	public var name: String {
		get {
			switch (self) {
			case .none				: return "none"
			case .weight			: return "weight"
			case .bloodpressure		: return "bloodpressure"
			case .oxygensaturation	: return "oxygensaturation"
			case .bloodglucose		: return "bloodglucose"
			case .pedometer			: return "pedometer"
			case .thermometer		: return "thermometer"
			case .hemoglobin		: return "hemoglobin"
			case .ekg				: return "ekg"
			case .spirometer		: return "spirometer"
			}
		}
	}
	
	public var title: String {
		get {
			switch (self) {
			case .none				: return "None"
			case .weight			: return "Weight Scale"
			case .bloodpressure		: return "Blood Pressure Monitor"
			case .oxygensaturation	: return "Pulse Ox Monitor"
			case .bloodglucose		: return "Glocuse Monitor"
			case .pedometer			: return "Activity Tracker"
			case .thermometer		: return "Thermometer"
			case .hemoglobin		: return "Hemoglobin Monitor"
			case .ekg				: return "EKG Monitor"
			case .spirometer		: return "Spirometer"
			}
		}
	}
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
public enum CIDeviceType: String, CaseIterable {
	case none								= "none"
	case weightscale_welchallyn_rpmscale100	= "weightscale_welchallyn_rpmscale100"
	case weightscale_ihealth_hs4			= "weightscale_ihealth_hs4"
	case weightscale_and_352ble				= "weightscale_and_352ble"
	case weightscale_and_356ble				= "weightscale_and_356ble"
	case weightscale_andesfit_b883			= "weightscale_andesfit_b883"
	case weightscale_fora_tngscale			= "weightscale_fora_tngscale"
	case weightscale_beurer_by90			= "weightscale_beurer_by90"
	case weightscale_ihealth_hs4s			= "weightscale_ihealth_hs4s"
	case weightscale_ihealth_hs2s			= "weightscale_ihealth_hs2s"
	case weightscale_omron_bcm500			= "weightscale_omron_bcm500"
	case bpcuff_welchallyn_surebp			= "bpcuff_welchallyn_surebp"
	case bpcuff_and_651ble					= "bpcuff_and_651ble"
	case bpcuff_ihealth_bp5					= "bpcuff_ihealth_bp5"
	case bpcuff_omron_6350					= "bpcuff_omron_6350"
	case bpcuff_omron_7000					= "bpcuff_omron_7000"
	case bpcuff_omron_7450					= "bpcuff_omron_7450"
	case bpcuff_ihealth_kn550bt				= "bpcuff_ihealth_kn550bt"
	case bpcuff_andesfit_b102w				= "bpcuff_andesfit_b102w"
	case bpcuff_fora_p20b					= "bpcuff_fora_p20b"
	case bpcuff_omron_9210					= "bpcuff_omron_9210"
	case bpcuff_and_651bles					= "bpcuff_and_651bles"
	case bpcuff_cvs_800						= "bpcuff_cvs_800"
	case pulseox_nonin_3230					= "pulseox_nonin_3230"
	case pulseox_ihealth_po3				= "pulseox_ihealth_po3"
	case pulseox_andesfit_b06				= "pulseox_andesfit_b06"
	case pulseox_fora_tngspo2				= "pulseox_fora_tngspo2"
	case glucose_roche_accuchekguide		= "glucose_roche_accuchekguide"
	case glucose_fora_premiumv10			= "glucose_fora_premiumv10"
	case glucose_roche_accuchekinstant		= "glucose_roche_accuchekinstant"
	case activity_indiehealth_mambo2		= "activity_indiehealth_mambo2"
	case activity_j1790						= "activity_j1790"
	case thermometer_ihealth_ts28b			= "thermometer_ihealth_ts28b"
	case thermometer_andesfit_ab38a			= "thermometer_andesfit_ab38a"
	case thermometer_fora_ir20b				= "thermometer_fora_ir20b"
	case thermometer_beurer_ft95			= "thermometer_beurer_ft95"
	case hemoglobin_pts_a1cnowplus			= "hemoglobin_pts_a1cnowplus"
	case ekg_alivecor						= "ekg_alivecor"
	case spirometer_mir						= "spirometer_mir"

	public var name: String {
		get {
			switch (self) {
			case .none:									return "none"
			case .weightscale_welchallyn_rpmscale100:	return "Welch Allyn Home™ Scale"
			case .weightscale_ihealth_hs4:				return "iHealth® Lite Scale (HS4)"
			case .weightscale_ihealth_hs4s:				return "iHealth® Lite Scale (HS4S)"
			case .weightscale_and_352ble:				return "A&D UC-352BLE"
			case .weightscale_and_356ble:				return "A&D UC-356BLE"
			case .weightscale_andesfit_b883:			return "AndesFIT B883"
			case .weightscale_fora_tngscale:			return "Fora® TNG Scale"
			case .weightscale_beurer_by90:				return "Beurer BY90"
			case .weightscale_ihealth_hs2s:				return "iHealth® Nexus Pro"
			case .weightscale_omron_bcm500:				return "Omron BCM-500"
			case .bpcuff_welchallyn_surebp:				return "WelchAllyn SureBP"
			case .bpcuff_and_651ble:					return "A&D UA-651BLE"
			case .bpcuff_ihealth_bp5:					return "iHealth® Feel BP5"
			case .bpcuff_omron_6350:					return "Omron® BP6350"
			case .bpcuff_omron_7000:					return "Omron® BP7000"
			case .bpcuff_omron_7450:					return "Omron® BP7450"
			case .bpcuff_omron_9210:					return "Omron® HEM-9210T"
			case .bpcuff_ihealth_kn550bt:				return "iHealth® Track"
			case .bpcuff_andesfit_b102w:				return "AndesFIT B102W"
			case .bpcuff_fora_p20b:						return "Fora® P20b"
			case .bpcuff_and_651bles:					return "A&D UA-651BLES"
			case .bpcuff_cvs_800:						return "CVS Series 800"
			case .pulseox_nonin_3230:					return "Nonin 3230"
			case .pulseox_ihealth_po3:					return "iHealth® Air"
			case .pulseox_andesfit_b06:					return "AndesFit B06"
			case .pulseox_fora_tngspo2:					return "Fora® TNG SpO2"
			case .glucose_roche_accuchekguide:			return "Roche Accu-chek® Guide"
			case .glucose_roche_accuchekinstant:		return "Roche Accu-chek® Instant"
			case .glucose_fora_premiumv10:				return "Fora® Premium V10"
			case .activity_indiehealth_mambo2:			return "Indiehealth Mambo2"
			case .activity_j1790:						return "J1790"
			case .thermometer_ihealth_ts28b:			return "iHealth® TS28B"
			case .thermometer_andesfit_ab38a:			return "AndesFIT B38A"
			case .thermometer_fora_ir20b:				return "Fora® IR20b"
			case .thermometer_beurer_ft95:				return "Beurer FT95"
			case .hemoglobin_pts_a1cnowplus:			return "PTS Diagnostics A1CNow+"
			case .ekg_alivecor:							return "AliveCor EKG"
			//case .ekg_alivecor_6l:						return "AliveCor 6-Lead"
			case .spirometer_mir:						return "MIR Spirobank Smart"
			}
		}
	}
	
	public var measurementType: String {
		get {
			switch (self) {
			case .none:									return CIMeasurementType.none.name
			case .weightscale_welchallyn_rpmscale100,
				 .weightscale_ihealth_hs4,
				 .weightscale_ihealth_hs4s,
				 .weightscale_and_352ble,
				 .weightscale_and_356ble,
				 .weightscale_andesfit_b883,
				 .weightscale_fora_tngscale,
				 .weightscale_beurer_by90,
				 .weightscale_ihealth_hs2s,
				 .weightscale_omron_bcm500:				return CIMeasurementType.weight.name
			case .bpcuff_welchallyn_surebp,
				 .bpcuff_and_651ble,
				 .bpcuff_ihealth_bp5,
				 .bpcuff_omron_6350,
				 .bpcuff_omron_7000,
				 .bpcuff_omron_7450,
				 .bpcuff_omron_9210,
				 .bpcuff_ihealth_kn550bt,
				 .bpcuff_andesfit_b102w,
				 .bpcuff_fora_p20b,
				 .bpcuff_and_651bles,
				 .bpcuff_cvs_800:						return CIMeasurementType.bloodpressure.name
			case .pulseox_nonin_3230,
				 .pulseox_ihealth_po3,
				 .pulseox_andesfit_b06,
				 .pulseox_fora_tngspo2:					return CIMeasurementType.oxygensaturation.name
			case .glucose_roche_accuchekguide,
				 .glucose_roche_accuchekinstant,
				 .glucose_fora_premiumv10:				return CIMeasurementType.bloodglucose.name
			case .activity_indiehealth_mambo2,
				 .activity_j1790:						return CIMeasurementType.pedometer.name
			case .thermometer_ihealth_ts28b,
				 .thermometer_andesfit_ab38a,
				 .thermometer_fora_ir20b,
				 .thermometer_beurer_ft95:				return CIMeasurementType.thermometer.name
			case .hemoglobin_pts_a1cnowplus:			return CIMeasurementType.hemoglobin.name
			case .ekg_alivecor:							return CIMeasurementType.ekg.name
			case .spirometer_mir:						return CIMeasurementType.spirometer.name
			}
		}
	}

	public func idFromOldCode(_ code: Int) -> CIDeviceType {
		switch (code) {
		case 10000: return .none
		case 10100: return .weightscale_welchallyn_rpmscale100
		case 10101: return .weightscale_ihealth_hs4
		case 10102: return .weightscale_and_352ble
		case 10103: return .weightscale_andesfit_b883
		case 10104: return .weightscale_fora_tngscale
		case 10105: return .weightscale_beurer_by90
		case 10106: return .weightscale_ihealth_hs4s
		case 10107: return .weightscale_ihealth_hs2s
		case 10200: return .bpcuff_welchallyn_surebp
		case 10201: return .bpcuff_and_651ble
		case 10202: return .bpcuff_ihealth_bp5
		case 10203: return .bpcuff_omron_6350
		case 10204: return .bpcuff_omron_7000
		case 10205: return .bpcuff_omron_7450
		case 10206: return .bpcuff_ihealth_kn550bt
		case 10207: return .bpcuff_andesfit_b102w
		case 10208: return .bpcuff_fora_p20b
		case 10209: return .bpcuff_omron_9210
		case 10210: return .bpcuff_and_651bles
		case 10300: return .pulseox_nonin_3230
		case 10301: return .pulseox_ihealth_po3
		case 10302: return .pulseox_andesfit_b06
		case 10303: return .pulseox_fora_tngspo2
		case 10400: return .glucose_roche_accuchekguide
		case 10401: return .glucose_fora_premiumv10
		case 10402: return .glucose_roche_accuchekinstant
		case 10500: return .activity_indiehealth_mambo2
		case 10501: return .activity_j1790
		case 10600: return .thermometer_ihealth_ts28b
		case 10601: return .thermometer_andesfit_ab38a
		case 10602: return .thermometer_fora_ir20b
		case 10700: return .hemoglobin_pts_a1cnowplus
		default: return .none
		}
	}

	public var bondRequired: Bool {
		get {
			switch (self) {
			case .weightscale_and_352ble,
				 .weightscale_omron_bcm500,
				 .bpcuff_and_651ble,
				 .bpcuff_ihealth_bp5,
				 .bpcuff_omron_6350,
				 .bpcuff_omron_7000,
				 .bpcuff_omron_7450,
				 .bpcuff_omron_9210,
				 .bpcuff_and_651bles,
				 .pulseox_nonin_3230,
				 .glucose_roche_accuchekguide,
				 .glucose_fora_premiumv10,
				 .glucose_roche_accuchekinstant,
				 .activity_indiehealth_mambo2,
				 .hemoglobin_pts_a1cnowplus,
				 .thermometer_beurer_ft95,
				 .ekg_alivecor:						return true
			default: return false
			}
		}
	}
  
 	public var iHealthCertRequired: Bool {
		get {
			switch self {
			case .weightscale_ihealth_hs4,
				 .weightscale_ihealth_hs4s,
				 .weightscale_ihealth_hs2s,
				 .bpcuff_ihealth_bp5,
				 .bpcuff_ihealth_kn550bt,
				 .pulseox_ihealth_po3,
				 .thermometer_ihealth_ts28b:			return true
			default: return false
			}
		}
	}

	public var AliveCorCertRequired: Bool {
		get {
			switch self {
			case .ekg_alivecor:						return true
			default: return false
			}
		}
	}

	public static func getDevicesOfMeasurementType(_ name: String) -> [CIDeviceType] {
		var returnValue = [CIDeviceType]()

		for type in CIDeviceType.allCases {
			if (type.measurementType == name) { returnValue.append(type) }
		}
		
		return (returnValue)
	}
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
public enum CIUoM: String, CaseIterable {
	case None						= "NONE"
	case BeatsPerMinute				= "BPM"
	case Celcius					= "C"
	case Centimeters				= "CM"
	case Fahrenheit					= "F"
	case Inches						= "IN"
	case Kilogram					= "KG"
	case Litre						= "L"
	case LitresPerMinute			= "L_MIN"
	case MilligramsPerDecilitre		= "MGDL"
	case MillimetresOfMercury		= "MMHG"
	case MillimolesPerLitre			= "MMOL_L"
	case MillimolesPerMole			= "MMOL_MOL"
	case KilogramsPerLitre			= "KG_L"
	case MolesPerLitre				= "MOL_L"
	case Percent					= "PERCENT"
	case Pound						= "LBS"
	case StepsPerDay				= "STEPS_DAY"
	case Gram						= "G"

	public var name: String {
		get {
			switch (self) {
			case .None						: return "None"
			case .BeatsPerMinute			: return "BpM"
			case .Celcius					: return "C"
			case .Centimeters				: return "cm"
			case .Fahrenheit				: return "F"
			case .Inches					: return "in"
			case .Kilogram					: return "kg"
			case .Litre						: return "L"
			case .LitresPerMinute			: return "L_min"
			case .MilligramsPerDecilitre	: return "mgdl"
			case .MillimetresOfMercury		: return "mmHg"
			case .MillimolesPerLitre		: return "mmol_L"
			case .MillimolesPerMole			: return "mmol_mol"
			case .KilogramsPerLitre			: return "kg_l"
			case .MolesPerLitre				: return "mol_l"
			case .Percent					: return "Percent"
			case .Pound						: return "Lbs"
			case .StepsPerDay				: return "steps_day"
			case .Gram						: return "g"
			}
		}
	}

}

//--------------------------------------------------------------------------------
//
// Units to use for display weight on some scales
//
//--------------------------------------------------------------------------------
@objc public enum CIWeightUnits: Int, CaseIterable {
	case kg			= 1
	case lb			= 2
	case stone		= 3
	case unknown	= 99
	
	var name: String {
		switch (self) {
		case .kg		: return ("kg")
		case .lb		: return ("lb")
		case .stone		: return ("stone")
		case .unknown	: return ("unknown")
		}
	}
}

//--------------------------------------------------------------------------------
//
// Units to use for display weight on some scales
//
//--------------------------------------------------------------------------------
@objc public enum CIHeightUnits: Int, CaseIterable {
	case meters		= 1
	case inches		= 2
	case unknown	= 99
	
	var name: String {
		switch (self) {
		case .meters	: return ("m")
		case .inches	: return ("in")
		case .unknown	: return ("unknown")
		}
	}
}

//--------------------------------------------------------------------------------
//
// Units to use for display temperature
//
//--------------------------------------------------------------------------------
@objc public enum CITemperatureUnits: Int, CaseIterable {
	case celsius	= 1
	case farenheit	= 2
	case unknown	= 99
	
	var name: String {
		switch (self) {
		case .celsius	: return ("C")
		case .farenheit	: return ("F")
		case .unknown	: return ("unknown")
		}
	}
}

//--------------------------------------------------------------------------------
//
// Units to use for display glucose units
//
//--------------------------------------------------------------------------------
@objc public enum CIGlucoseUnits: Int, CaseIterable {
	case kg_L		= 1
	case mol_L		= 2
	case mg_dL		= 3
	case unknown	= 99
	
	var name: String {
		switch (self) {
		case .kg_L		: return ("kg/L")
		case .mol_L		: return ("mol/L")
		case .mg_dL		: return ("mg/dL")
		case .unknown	: return ("unknown")
		}
	}
}

//--------------------------------------------------------------------------------
//
// Location where glucose taken
//
//--------------------------------------------------------------------------------
@objc public enum CIGlucoseLocation: Int, CaseIterable {
	case reserved		= 0
	case finger			= 1
	case alternate_site	= 2
	case earlobe		= 3
	case control		= 4
	case unknown		= 99
	
	var name: String {
		switch (self) {
		case .reserved			: return ("Reserved for future use")
		case .finger			: return ("Finger")
		case .alternate_site	: return ("Alternate Site Test (AST)")
		case .earlobe			: return ("Earlobe")
		case .control			: return ("Control solution")
		case .unknown			: return ("unknown")
		}
	}
}

//--------------------------------------------------------------------------------
//
// Type of glucose
//
//--------------------------------------------------------------------------------
@objc public enum CIGlucoseType: Int, CaseIterable {
	case reserved				= 0
	case capillary_whole		= 1
	case capillary_plasma		= 2
	case venous_whole			= 3
	case venous_plasma			= 4
	case arterial_whole			= 5
	case arterial_plasma		= 6
	case undetermined_whole		= 7
	case undetermined_plasma	= 8
	case interstitial_fluid		= 9
	case control				= 10
	case unknown				= 99
	
	var name: String {
		switch (self) {
		case .reserved				: return ("Reserved for future use")
		case .capillary_whole		: return ("Capillary Whole blood")
		case .capillary_plasma		: return ("Capillary Plasma")
		case .venous_whole			: return ("Venous Whole blood")
		case .venous_plasma			: return ("Venous Plasma")
		case .arterial_whole		: return ("Arterial Whole blood")
		case .arterial_plasma		: return ("Arterial Plasma")
		case .undetermined_whole	: return ("Undetermined Whole blood")
		case .undetermined_plasma	: return ("Undetermined Plasma")
		case .interstitial_fluid	: return ("Interstitial Fluid (ISF)")
		case .control				: return ("Control Solution")
		case .unknown				: return ("unknown")
		}
	}
}

//--------------------------------------------------------------------------------
//
// Types to use for the Indie Health activity tracker
//
//--------------------------------------------------------------------------------
@objc public enum CITargetState: Int, CaseIterable {
	case steps		= 1
	case calories	= 2
	case distance	= 3
	case exercise	= 4
	
	var ihMamboEncoding: UInt8 {
		switch (self) {
		case .steps		: return (0x01)
		case .calories	: return (0x02)
		case .distance	: return (0x03)
		case .exercise	: return (0x04)
		}
	}
}

//--------------------------------------------------------------------------------
//
// Internal strings for JSON values
//
//--------------------------------------------------------------------------------
enum CIKeys: String {
	case has_bmi_and_height			= "Has BMI and Height"
	case has_user_id				= "Has User ID"
	case has_timestamp				= "Has Timestamp"
	case user_id					= "User ID"
	case heart_rate					= "Heart Rate"
	case oxygen_saturation			= "SpO2"
	case perfusion_index			= "Perfusion Index"
	case systolic					= "Systolic"
	case diastolic					= "Diastolic"
	case mean_arterial				= "Mean Arterial"
	case epoch						= "Epoch"
	case weight_value				= "Weight"
	case bp_units					= "Units"
	case weight_units				= "Weight Units"
	case height_units				= "Height Units"
	case glucose_units				= "Glucose Concentration Units"
	case glucose_location			= "Concentration Location"
	case glucose_type				= "Concentration Type"
	case glucose_concentration		= "concentration"
	case temp_units					= "Temperature Units"
	case location					= "Location"
	case type						= "Type"
	case temperature				= "Temperature"
	case height_value				= "Height"
	case bmi_value					= "BMI"
	case atc_original				= "Original ATC"
	case atc_enhanced				= "Enhanced ATC"
	case ekg_result					= "EKG Result"
	case pdf_report					= "PDF Report"
}

public enum CIAttributeKeys: String {
	case custom    					= "custom"
	case device_information_service	= "DIS"
	case blood_pressure_service		= "BPS"
	case current_time_service		= "CTS"
	case battery_service			= "BAS"
	case weight_scale_service		= "WSS"
	case pulse_ox_service			= "POX"
	case glucose_service			= "GLS"
	case health_thermometer_service	= "HTS"
	case body_composition_service	= "BCS"
	case identifier					= "identifier"
	
	public var title: String {
		switch (self) {
		case .blood_pressure_service		: return ("Blood Pressure Service Features")
		case .battery_service				: return ("Battery Service")
		case .device_information_service	: return ("Device Information Service")
		case .weight_scale_service			: return ("Weight Scale Service")
		case .glucose_service				: return ("Glucose Service")
		case .health_thermometer_service	: return ("Health Thermometer Service")
		case .custom						: return ("Custom")
		case .current_time_service			: return ("Current Time Service")
		case .pulse_ox_service				: return ("Pulse Ox Service")
		case .body_composition_service		: return ("Body Composition Service")
		case .identifier					: return ("Identifier")
		}
	}
}

var log							: Log!
var gblTargetState				: CITargetState	= .steps
var gblWeight					: Double = 0.0
var gblHeight					: Double = 0.0
var gblTarget					: Double = 0.0

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
extension CBDescriptor {
	func prettyID() -> String { return self.uuid.uuidString.uppercased() }
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
extension CBService {
	func prettyID() -> String { return self.uuid.uuidString.uppercased() }
}

//--------------------------------------------------------------------------------
//
//
//
//--------------------------------------------------------------------------------
extension CBCharacteristic {
	func prettyID() -> String { return self.uuid.uuidString.uppercased() }
}
