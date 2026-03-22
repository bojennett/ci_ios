//
//  MainViewController.swift
//  CIbtsdktest
//
//  Created by Joseph Bennett on 12/6/22.
//  Copyright © 2022 CareInnovations. All rights reserved.
//

import UIKit
import SwiftUI
import biocorp_btsdk

class MainViewController: ciBaseViewController {
	
	internal var mID			: String	= ""
	internal var prefs			= Preferences()
					
	internal var prefWrap		: preferencesWrapper	= preferencesWrapper()
	internal var sdkWrap		: sdkWrapper			= sdkWrapper()
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func viewDidLoad() {
		super.viewDidLoad()
						
		self.navigationItem.title	= "Biocorp SDK Test"
		
		let contentView = UIHostingController(rootView: mainView(prefWrapper: prefWrap, sdkWrap: sdkWrap))

		contentView.view.translatesAutoresizingMaskIntoConstraints						= false

		addChildViewController(contentView)
		
		view.addSubview(contentView.view)
		contentView.view.topAnchor.constraint(equalTo:view.topAnchor).isActive			= true
		contentView.view.bottomAnchor.constraint(equalTo:view.bottomAnchor).isActive	= true
		contentView.view.leftAnchor.constraint(equalTo:view.leftAnchor).isActive		= true
		contentView.view.rightAnchor.constraint(equalTo:view.rightAnchor).isActive		= true
		
		contentView.rootView.selected = { id in
			log?.v ("id: \(id)")
			self.mID	= id
			self.performSegue(withIdentifier: "deviceSegue", sender: self)
		}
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
		
		prefWrap.refresh()
		sdkWrap.attach()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
		if (segue.identifier == "deviceSegue") {
			let nextView		= segue.destination as! DeviceViewController
			nextView.id			= mID
		}
	}
}

struct mainView: View {
	@ObservedObject var prefWrapper	: preferencesWrapper
	@ObservedObject var sdkWrap		: sdkWrapper
	
	@State private var mBusy		: Bool		= false
	@State private var mState		: String	= "Searching"
	
	internal var prefs				= Preferences()
	
	var selected: ((String)->())?

	var body: some View {
		List {
			Section (header: Text ("Commands")) {
				if (mBusy) {
					DetailCell(text: "Pairing Status", detail: mState)
					Button {
						gblSDK?.stop()
					} label: {
						DetailCell(text: "Cancel", detail: "")
					}
				}
				else {
					Button(action: {
						gblSDK?.progress = { uid, progress in
							log?.v ("progress - \(uid): \(progress.name)")
							mState = progress.name
						}
						
						gblSDK?.pairingFailure = { uid, error in
							log?.e ("pairingFailure - \(uid): \(error.name)")
							mBusy	= false
						}
						
						gblSDK?.pairingSuccess = { uid, deviceInfo, attributes, indexes in
							log?.v ("pairingSuccess - \(uid): Attributes = \(attributes), Indexes = \(indexes)")

							//devProperties.update(uid, deviceInfo: deviceInfo, attributes: attributes, indexes: indexes)
							prefs.setDevice(uid, deviceInfo, attributes, indexes)
							prefWrapper.refresh()
							gblSDK?.addPairedDevice(uid, attributes: attributes, indexes: indexes)

							mBusy	= false
						}

						mState	= "Searching"
						mBusy	= true
						gblSDK?.stop()
						
						DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
							gblSDK?.pair()
						})
					}, label: {
						SemiBoldCaption (text: "Pair New Device")
					})
					.frame(maxWidth: .infinity)
				}
			}
			
			let devices				= prefWrapper.devices
			if (devices.count > 0) {
				Section (header: Text ("Devices")) {
					ForEach (devices, id: \.self) { key in
						Button {
							log?.v ("key: \(key)")
							selected?(key)
						} label: {
							NavigationCell(text: key)
						}
					}
				}
			}
		}
	}
}
