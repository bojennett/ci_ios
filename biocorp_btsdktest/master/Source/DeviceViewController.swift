//
//  MainViewController.swift
//  CIFrameworkSampleApp
//
//  Created by Bill Johnson on 2/16/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit
import SwiftUI
import biocorp_btsdk

class DeviceViewController: ciBaseViewController {
	var id:		String	= ""

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
						
		self.navigationItem.title						= "Biocorp SDK Test"
				
		let devProperties = deviceProperties(id)
		
		let contentView = UIHostingController(rootView: deviceView(devProperties: devProperties))

		contentView.view.translatesAutoresizingMaskIntoConstraints						= false

		addChildViewController(contentView)
		
		view.addSubview(contentView.view)
		contentView.view.topAnchor.constraint(equalTo:view.topAnchor).isActive			= true
		contentView.view.bottomAnchor.constraint(equalTo:view.bottomAnchor).isActive	= true
		contentView.view.leftAnchor.constraint(equalTo:view.leftAnchor).isActive		= true
		contentView.view.rightAnchor.constraint(equalTo:view.rightAnchor).isActive		= true
		
		contentView.rootView.removed = {
			devProperties.clear()
			
			self.navigationController?.popViewController(animated: true)
		}
    }	
}


struct deviceView: View {
	@ObservedObject var devProperties		: deviceProperties
	
	@State private var status				: String	= "Idle"
	@State private var mShowUnpairDialog	: Bool		= false
	@State private var mBusy				: Bool		= false
	
	var removed: (()->())?

	var body: some View {
		VStack {
			VStack {
				SemiBoldCaption(text: status).padding(5)
			}
			.frame(maxWidth: .infinity).background(Color.green)
			
			List {
				if let deviceInfo = devProperties.deviceInfoStruct {
					Section (header: Text("Device Information")) {
						DetailCell(text: "Manufacturer Name", detail: "\(deviceInfo.manufacturerName)")
						DetailCell(text: "Model Number", detail: "\(deviceInfo.modelNumber)")
						DetailCell(text: "Serial Number", detail: "\(deviceInfo.serialNumber)")
						DetailCell(text: "Hardware Revision", detail: "\(deviceInfo.hardwareRevision)")
						DetailCell(text: "Firmware Revision", detail: "\(deviceInfo.firmwareRevision)")
						DetailCell(text: "Software Revision", detail: "\(deviceInfo.softwareRevision)")
						DetailCell(text: "Hardware Serial Number", detail: "\(deviceInfo.hardwareSerialNumber)")
					}
				}

				if let attributes = devProperties.attributesStruct {
					Section (header: Text("Properties")) {
						DetailCell(text: "Key", detail: "\(attributes.key)")
						DetailCell(text: "Registration ID", detail: "\(attributes.rID)")
					}
				}
				
				if let indexes = devProperties.indexesStruct {
					Section (header: Text("DUIDs")) {
						DetailCell(text: "Trace DUID", detail: "\(indexes.trace_duid)")
						DetailCell(text: "Error DUID", detail: "\(indexes.error_duid)")
						DetailCell(text: "Injection DUID", detail: "\(indexes.injection_duid)")
						Button(action: {
							self.devProperties.resetDUID()
						}, label: {
							SemiBoldCaption (text: "Reset DUIDs")
						})
						.frame(maxWidth: .infinity)
					}
					
					Section (header: Text("Time")) {
						DetailCell(text: "RTC ID", detail: "\(indexes.rtc_id)")
						DetailCell(text: "Offset", detail: "\(indexes.offset)")
					}
				}
				
				Section (header: Text("Injections")) {
					if let injections = devProperties.injections {
					}
				}
			}
			
			VStack {
				Text("")
				
				if ((devProperties.attributes != "") && (devProperties.indexes != "")) {
					if (mBusy) {
						Button(action: {
							gblSDK?.progress = { uid, progress in
								log?.v ("progress - \(uid): \(progress.name)")
								status = progress.name
							}
							
							gblSDK?.disconnected = { uid in
								mBusy = false
							}

							gblSDK?.stop()
							mBusy = false
						}, label: {
							SemiBoldCaption (text: "Cancel")
						})
						.frame(maxWidth: .infinity)
					}
					else {
						Button(action: {
							gblSDK?.progress = { uid, progress in
								log?.v ("progress - \(uid): \(progress.name)")
								status = progress.name
							}
							
							gblSDK?.disconnected = { uid in
								mBusy = false
							}
							
							mBusy = true
							
							gblSDK?.addPairedDevice(devProperties.id, attributes: devProperties.attributes, indexes: devProperties.indexes)
							gblSDK?.scan()
						}, label: {
							SemiBoldCaption (text: "Scan/Measure")
						})
						.frame(maxWidth: .infinity)
					}
						
					Text("")

					Button(action: {
						gblSDK?.progress = { uid, progress in
							log?.v ("progress - \(uid): \(progress.name)")
							status = progress.name

							if (progress == .removeNotConnected) {
								log?.e ("Could not remove via SDK (though it tried).  Just removing it manually")
								removed?()
							}

							if (progress == .removeNotFound) {
								log?.e ("Could not remove via SDK (it didn't try).  Just removing it manually")
								removed?()
							}
							
							if (progress == .removing) {
								log?.v ("SDK telling me its removing")
							}
							
							if (progress == .removed) {
								log?.v ("Indicated the device successfully removed")
								removed?()
							}
						}

						mShowUnpairDialog.toggle()
					}, label: {
						SemiBoldCaption (text: "Unpair")
					})
					.frame(maxWidth: .infinity)
				}
				else {
					Button(action: {
						gblSDK?.progress = { uid, progress in
							log?.v ("progress - \(uid): \(progress.name)")
							status = progress.name
						}
						
						gblSDK?.pairingFailure = { uid, error in
							log?.e ("pairingFailure - \(uid): \(error.name)")
						}
						
						gblSDK?.pairingSuccess = { uid, deviceInfo, attributes, indexes in
							log?.v ("pairingSuccess - \(uid): Attributes = \(attributes), Indexes = \(indexes)")

							devProperties.update(uid, deviceInfo: deviceInfo, attributes: attributes, indexes: indexes)
							gblSDK?.addPairedDevice(uid, attributes: attributes, indexes: indexes)
						}

						gblSDK?.pair()
					}, label: {
						SemiBoldCaption (text: "Pair")
					})
					.frame(maxWidth: .infinity)

				}
				
				Text("")
			}
			.frame(maxWidth: .infinity).background(Color.gray)
		}
		.alert(isPresented: $mShowUnpairDialog) {
			Alert (
				title: Text("Confirm"),
				message: Text("Are you sure you want to unpair?"),
				primaryButton: .default(
					Text("Yes"),
					action: {
						gblSDK?.removePairedDevice(devProperties.id)
					}
				),
				secondaryButton: .cancel(
					Text("No"),
					action: { }
				)
			)

		}
	}
}
