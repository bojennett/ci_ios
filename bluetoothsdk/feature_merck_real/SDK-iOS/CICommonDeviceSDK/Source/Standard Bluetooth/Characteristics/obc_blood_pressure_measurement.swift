//
//  obc_blood_pressure_measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_blood_pressure_measurement: ci_obc_template {

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		// do nothing
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			log.v("Data = \(data.hexString)")
			pMeasurements.append(_parseMeasurement(data))
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		pPeripheral?.setNotifyValue(true, for: characteristic)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("(\(isNotifying)) - do nothing")
	}

}

// MARK: Parse Measurement data
extension obc_blood_pressure_measurement {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func _dataIndexes(hasTimeStamp: Bool, hasPulseRate: Bool, hasUserID: Bool, hasMeasurementStatus: Bool) -> (Int, Int, Int, Int) {
		var timeStampIndex			= -1
		var pulseRateIndex			= -1
		var userIDIndex				= -1
		var measurementStatusIndex	= -1
		
		if (hasTimeStamp == true) {
			timeStampIndex	= 7
			
			if (hasPulseRate == true) {
				pulseRateIndex = 14
				
				if (hasUserID == true) {
					userIDIndex	= 16
					
					if (hasMeasurementStatus == true) { measurementStatusIndex = 17 }
				}
				else {
					if (hasMeasurementStatus == true) { measurementStatusIndex = 16 }
				}
			}
			else {
				if (hasUserID == true) {
					userIDIndex = 14
					
					if (hasMeasurementStatus == true) { measurementStatusIndex = 15 }
				}
				else {
					if (hasMeasurementStatus == true) { measurementStatusIndex = 14 }
				}
			}
		}
		else {
			if (hasPulseRate == true) {
				pulseRateIndex = 7
				
				if (hasUserID == true) {
					userIDIndex	= 9
					
					if (hasMeasurementStatus == true) { measurementStatusIndex = 10 }
				}
				else {
					if (hasMeasurementStatus == true) { measurementStatusIndex = 9 }
				}
			}
			else {
				if (hasUserID == true) {
					userIDIndex = 7
					
					if (hasMeasurementStatus == true) { measurementStatusIndex = 8 }
				}
				else {
					if (hasMeasurementStatus == true) { measurementStatusIndex = 7 }
				}
			}
		}
		
		return (timeStampIndex, pulseRateIndex, userIDIndex, measurementStatusIndex)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func _parseMeasurementStatus(_ data: Data) -> ([ String : String ]) {
		var status					= [ String : String ]()
		
		let value					= (UInt16(data[1]) << 8) | (UInt16(data[0]))
		let body_movement_flag		= Bool((value & 0x0001) != 0)
		let cuff_fit_flag			= Bool((value & 0x0002) != 0)
		let irregular_pulse_flag	= Bool((value & 0x0004) != 0)
		let rate_range				=  Int((value & 0x0018)) >> 3
		let position_flag			= Bool((value & 0x0020) != 0)
		
		if (body_movement_flag   == true) { status["body_movement"]		= "true" }
		if (cuff_fit_flag        == true) { status["cuff_too_loose"]	= "true" }
		if (irregular_pulse_flag == true) { status["irregular_pulse"]	= "true" }
		if (position_flag        == true) { status["improper_position"]	= "true" }
		if (rate_range == 0)              { status["pulse_range"]		= "within_range" }
		if (rate_range == 1)              { status["pulse_range"]		= "exceeds_upper_limit" }
		if (rate_range == 2)              { status["pulse_range"]		= "below_lower_limit" }
		
		return (status)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func _parseMeasurement(_ measurementData: Data) -> ([ String: String]){
		var measurement				= [ String : String ]()
		
		let flags					= measurementData[0]
		let units_flag				= Bool((flags & 0x01) != 0)
		let time_stamp_flag			= Bool((flags & 0x02) != 0)
		let pulse_rate_flag			= Bool((flags & 0x04) != 0)
		let user_id_flag			= Bool((flags & 0x08) != 0)
		let measurement_status_flag	= Bool((flags & 0x10) != 0)
		
		let systolic_data			= measurementData.subdata(in: Range(NSMakeRange( 1, 2))!)
		let diastolic_data			= measurementData.subdata(in: Range(NSMakeRange( 3, 2))!)
		let mean_arerial_data		= measurementData.subdata(in: Range(NSMakeRange( 5, 2))!)
		
		let systolic				= ciUtilities.toLittleEndianSFloat(systolic_data)
		let diastolic				= ciUtilities.toLittleEndianSFloat(diastolic_data)
		let mean_arterial			= ciUtilities.toLittleEndianSFloat(mean_arerial_data)

		let (timeStampIndex, pulseRateIndex, userIDIndex, measurementStatusIndex) = _dataIndexes(hasTimeStamp: time_stamp_flag, hasPulseRate: pulse_rate_flag, hasUserID: user_id_flag, hasMeasurementStatus: measurement_status_flag)
		
		if (timeStampIndex != -1) {
			let year_data			= measurementData.subdata(in: Range(NSMakeRange(timeStampIndex, 2))!)
			let year				= Int((UInt16(year_data[1]) << 8) | UInt16(year_data[0]))
			let month				= Int(measurementData[timeStampIndex + 2])
			let day					= Int(measurementData[timeStampIndex + 3])
			let hour				= Int(measurementData[timeStampIndex + 4])
			let minute				= Int(measurementData[timeStampIndex + 5])
			let second				= Int(measurementData[timeStampIndex + 6])
			
			let dateString			= String(format: "%02d/%02d/%04d %02d:%02d:%02d",  month, day, year, hour, minute, second)
			
			let formatter			= DateFormatter()
			formatter.dateFormat	= "MM/dd/yyyy HH:mm:ss"
			if let date = formatter.date(from: dateString) {
				let epoch = date.timeIntervalSince1970
				measurement[CIKeys.epoch.rawValue] = String(format: "%0.0f", epoch)
			}
		}
		
		if (pulseRateIndex != -1) {
			let pulse_rate_data	= measurementData.subdata(in: Range(NSMakeRange(pulseRateIndex, 2))!)
			let pulse_rate		= ciUtilities.toLittleEndianSFloat(pulse_rate_data)
			
			measurement[CIKeys.heart_rate.rawValue]	= String(format: "%0.0f", pulse_rate)
		}
		
		if (userIDIndex != -1) {
			measurement[CIKeys.user_id.rawValue]	= String(format: "%d", measurementData[userIDIndex])
		}
		
		if (measurementStatusIndex != -1) {
			let measurement_status_data	= measurementData.subdata(in: Range(NSMakeRange(measurementStatusIndex, 2))!)
			
			let status	= _parseMeasurementStatus(measurement_status_data)
			measurement.merge(status) { (current, _) in current }
		}
		
		if (units_flag == true) { measurement[CIKeys.bp_units.rawValue]	= "kPa" }
		else { measurement[CIKeys.bp_units.rawValue]	= CIUoM.MillimetresOfMercury.name }
		
		if ((systolic == 2047.0) || (diastolic == 2047.0) || (mean_arterial == 2047.0)) {
			measurement["pulse_range"]	= "exceeds_upper_limit"
		}
		
		measurement[CIKeys.systolic.rawValue]		= String(format: "%0.0f", systolic)
		measurement[CIKeys.diastolic.rawValue]		= String(format: "%0.0f", diastolic)
		measurement[CIKeys.mean_arterial.rawValue]	= String(format: "%0.0f", mean_arterial)
		measurement[CIKeys.type.rawValue]			= CIMeasurementType.bloodpressure.name
		
		return (measurement)
	}
	
}
