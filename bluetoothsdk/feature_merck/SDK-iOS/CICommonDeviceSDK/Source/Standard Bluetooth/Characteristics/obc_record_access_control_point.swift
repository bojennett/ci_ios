//
//  obc_record_access_control_point.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 9/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_record_access_control_point: ci_obc_template {
	
	internal enum op_code_type: UInt8 {
		case reserved								= 0x00
		case report_stored_records					= 0x01
		case delete_stored_records					= 0x02
		case abort_operation						= 0x03
		case report_number_of_stored_records		= 0x04
		case number_of_stored_records_response		= 0x05
		case response_code							= 0x06
	}
	
	internal enum operator_type: UInt8 {
		case null_00								= 0x00
		case all_records							= 0x01
		case less_than_or_equal_to					= 0x02
		case greater_than_or_equal_to				= 0x03
		case within_range_of_inclusive				= 0x04
		case first_record							= 0x05
		case last_record							= 0x06
	}
	
	internal enum operand_type: UInt8 {
		case n_a									= 0x00
		case filter_parameters_01					= 0x01
		case filter_parameters_02					= 0x02
		case not_included							= 0x03
		case filter_parameters_04					= 0x04
		case number_of_records						= 0x05
		case request_op_code_response_code_value	= 0x06
	}

	internal enum response_code_values_type: UInt8 {
		case reserved								= 0x00
		case success								= 0x01
		case op_code_not_supported					= 0x02
		case invalid_operator						= 0x03
		case operator_not_supported					= 0x04
		case invalid_operand						= 0x05
		case no_records_found						= 0x06
		case abort_unsuccessful						= 0x07
		case procedure_not_completed				= 0x08
		case operand_not_supported					= 0x09
	}
	
	var completed		: Bool = false

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("Is Notifying: \(isNotifying)")
		if (isNotifying) { getRecordCount() }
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
			
			if (data.count == 4) {
				if let op_code_value = op_code_type(rawValue: data[0]),
				   let response_code_value = response_code_values_type(rawValue: data[3]) {
					
					if (op_code_value == .number_of_stored_records_response) {
						let number_of_records = ciUtilities.toLittleEndianInt16(data.subdata(in: Range(2...3)))
						if (number_of_records != 0) {
							log.v ("There are \(number_of_records) records to fetch")
							getAllRecords()
						}
						else {
							log.v ("No records to fetch.  Quit")
							completed = true
						}
						
					}
					
					else if (op_code_value == .response_code) {
						if (response_code_value == .success) {
							if let actual_opcode = op_code_type(rawValue: data[2]) {
								if (actual_opcode == .report_stored_records) {
									log.v ("Retrieved stored records successfully. Delete them")
									//deleteAllRecords()
									completed = true
								}
								
								//else if (actual_opcode == .delete_stored_records) {
									//log.v ("Deleted stored records successfully")
									//completed = true
								//}
								
								else {
									log.e ("Do not know what to do with this successful operation. Quit")
									completed = true
								}
							}
						}
						else {
							log.e ("Unsuccessful response.  Do not know what to do.  Quit")
							completed = true
						}
					}
					
					else {
						log.e ("Do not know this response.  Quit")
						completed = true
					}
									
				}
				else {
					log.e ("didUpdateValue -> couldn't decode value.")
				}
			}
			else {
				log.e ("didUpdateValue -> don't know how to parse the length of this data: \(data.count)")
			}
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
	func abortOperations() {
		log.v ("Abort any outstanding operations")
		
		var data	= Data()
		data.append(op_code_type.abort_operation.rawValue)

		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			DispatchQueue.main.async {
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func deleteAllRecords() {
		log.v (" ")
		
		var data	= Data()
		data.append(op_code_type.delete_stored_records.rawValue)
		data.append(operator_type.all_records.rawValue)

		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			DispatchQueue.main.async {
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getAllRecords() {
		log.v (" ")
		
		var data	= Data()
		data.append(op_code_type.report_stored_records.rawValue)
		data.append(operator_type.all_records.rawValue)

		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			DispatchQueue.main.async {
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getRecordCount() {
		log.v (" ")
		
		var data	= Data()
		data.append(op_code_type.report_number_of_stored_records.rawValue)
		data.append(operator_type.all_records.rawValue)

		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			DispatchQueue.main.async {
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

}
