//
//  ViewController.swift
//  connected
//
//  Created by Joseph A. Bennett on 5/10/21.
//

import UIKit
import CoreBluetooth

class ViewController: UIViewController {

	internal var mCentralManager	: CBCentralManager?
	internal let mServiceUUID		= "a500".uppercased()
	
	internal var myPeripheral		: CBPeripheral?

	override func viewDidLoad() {
		super.viewDidLoad()
		// Do any additional setup after loading the view.
		
		let backgroundQueue		= DispatchQueue.global(qos: DispatchQoS.QoSClass.background)
		mCentralManager = CBCentralManager(delegate: self, queue: backgroundQueue, options: nil)
	}


}

extension ViewController: CBCentralManagerDelegate {
	
	func centralManagerDidUpdateState(_ central: CBCentralManager) {
		if (central.state != .poweredOn) {
			print ("NOT POWERED ON")
		}
		else {
			print ("POWERED ON MAYBE")
			
			let uuid = CBUUID(string: mServiceUUID)
			
			let peripherals = mCentralManager?.retrieveConnectedPeripherals(withServices: [uuid])
			print ("\(peripherals)")

			if let peripherals = peripherals {
				for thisPeripheral in peripherals {
					myPeripheral = thisPeripheral
					myPeripheral?.delegate = self
				}
			}
			
			if let peripheral = myPeripheral {
				mCentralManager?.connect(peripheral, options: nil)
			}

		}
	}
	
	func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
		print ("didDiscover")
	}
	
	func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
		print ("didConnect")
		
		peripheral.discoverServices(nil)
	}
	
	func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
		print ("didFailToConnect")
	}
	
	func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
		print ("didDisconnectPeripheral")
	}
}

extension ViewController: CBPeripheralDelegate {
	
	func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
		print ("didDiscoverServices")
		
		if let services = peripheral.services {
			for service in services {
				print ("\(service.uuid.uuidString)")
				peripheral.discoverCharacteristics(nil, for: service)
			}
		}
	}
	
	func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
		print ("didDiscoverCharacteristics")
		
		if let characteristics = service.characteristics {
			for characteristic in characteristics {
				print ("\(service.uuid.uuidString): \(characteristic.uuid.uuidString)")
			}
		}
	}
}
