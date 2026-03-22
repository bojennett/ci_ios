//
//  acNavViewController.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/6/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import UIKit

class acNavViewController: UINavigationController {
	
	var disappeared:(()->())?

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    

	override func viewDidDisappear(_ animated: Bool) {
		super.viewDidDisappear(animated)
		
		disappeared?()
	}
	
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
