//
//  ActivationCodeView.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/7/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//


class ActivationCodeView: UIView {

	override func awakeFromNib() {

		super.awakeFromNib()

		codeField.layer.cornerRadius = 10.0
		codeField.layer.masksToBounds = true
		codeField.layer.borderColor = UIColor(red:0.753, green:0.753, blue:0.753, alpha:1.0).CGColor
		codeField.layer.borderWidth = 1.0
		
		let stretchableImage = UIImage(named: "TextField.png")!.resizableImageWithCapInsets(UIEdgeInsetsMake(27, 1, 27, 1))
		codeField.background = stretchableImage
	}

	var code: String {

		get {

			guard let code = codeField.text else {
				return ""
			}
			return code
		}
		
		set(newCode) {
			
			codeField.text = newCode
		}
	}

	@IBOutlet var codeField: UITextField!
}
