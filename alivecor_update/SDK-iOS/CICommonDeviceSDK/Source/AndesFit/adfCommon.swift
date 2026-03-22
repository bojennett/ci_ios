//
//  adfCommon.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/29/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class adfCommon: ci_device_template {
	
	internal enum state {
		case idle
		case pair_start
		case pair_configure
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_configure
		case measure_enable
		case measure_measure
		case measure_complete
		case measure_cancelled
	}

	internal var pState			: state = .idle
	internal var pDISConfigured	: Bool = false
	internal var pBASConfigured	: Bool = false

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func pair() {
		pState = .pair_start
		self.progress?(.searching)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func measure(_ attributes: String, indexes: String, uom: CIUoM) {
		super.measure(attributes, indexes: indexes, uom: uom)
		pState = .measure_start
		self.progress?(.searching)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func cancel() {
		log.v ("Cancel called: Current state is: \(pState)")

		switch (pState) {
		case .idle: break
		case .pair_start,
			 .pair_configure:
			self.pairingFailure?(.cancelled)
			pState = .idle
		case .pair_complete,
			 .pair_cancelled:
			pState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			pState = .idle
		case .measure_configure,
			 .measure_enable,
			 .measure_measure,
			 .measure_complete,
			 .measure_cancelled:
			pState = .measure_cancelled
			self.oktoDisconnect?(true)
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)

		if (pState == .pair_cancelled) { return }
		if (pState == .measure_cancelled) { return }

		switch (pState) {
		case .pair_start:		self.progress?(.configuring)
		case .measure_start:	self.progress?(.configuring)
		default:
			log.e ("Nothing to report for status \(pState) on connection")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		switch (pState) {
		case .pair_start,
			 .pair_configure:
			pState = .pair_configure
			self.progress?(.configuring)
		case .measure_start,
			 .measure_configure:
			pState = .measure_configure
			self.progress?(.configuring)
		default:
			log.e ("didDiscoverCharacteristics: Do not know what to do in state: \(pState)")
		}		
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		super.didDisconnect()
		log.v ("")
		
		
		switch (pState) {
		case .idle:					break
		case .pair_start:			self.pairingFailure?(.initializationError)
		case .pair_configure:		self.pairingFailure?(.peripheralConfigError)
		case .pair_complete:		break // Handled by subclass
		case .pair_cancelled:		self.pairingFailure?(.cancelled)
		case .measure_configure,
			 .measure_start,
			 .measure_enable,
			 .measure_measure:		self.measurementFailure?(.bluetoothCommunicationError)
		case .measure_complete:		break // Handled by subclass
		case .measure_cancelled:	self.measurementFailure?(.cancelled)
		}
		
		pState = .idle
		self.progress?(.idle)
	}

}
