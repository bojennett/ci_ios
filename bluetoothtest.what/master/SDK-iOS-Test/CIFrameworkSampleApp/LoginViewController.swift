//
//  LoginViewController.swift
//  CIFrameworkSampleApp
//
//  Created by Joseph A Bennett on 12/17/19.
//  Copyright © 2019 CareInnovations. All rights reserved.
//

import UIKit

class LoginViewController: ciBaseViewController {
	
	@IBOutlet internal weak var loginStackView	: UIStackView?
	@IBOutlet internal weak var loginField		: UITextField?
	@IBOutlet internal weak var passwordField	: UITextField?
	
	@IBOutlet internal weak var loginButton		: UIButton?
	@IBOutlet internal weak var bypassButton	: UIButton?
	
	@IBOutlet internal weak var bypassLabel		: UILabel?
	@IBOutlet internal weak var loginLabel		: UILabel?

    override func viewDidLoad() {
        super.viewDidLoad()
		
		if let passwordF = passwordField {
			loginStackView?.setCustomSpacing(20.0, after: passwordF)
		}
		
		loginField?.tag						= 0
		loginField?.placeholder				= "Login Email"
		loginField?.keyboardType			= .emailAddress
		loginField?.textContentType			= .emailAddress
		loginField?.autocorrectionType		= .no
		loginField?.delegate				= self
		
		passwordField?.tag					= 1
		passwordField?.placeholder			= "Password"
		passwordField?.keyboardType			= .default
		passwordField?.textContentType		= .password
		passwordField?.autocorrectionType	= .no
		passwordField?.isSecureTextEntry	= true
		passwordField?.delegate				= self
		
		loginButton?.setTitle("Login", for: .normal)
		bypassButton?.setTitle("Bypass login", for: .normal)
		
		bypassLabel?.numberOfLines			= 3
		bypassLabel?.text					= "Bypassing login will just capture data from a device, but not send to the Maestro server"
		
		loginLabel?.numberOfLines			= 3
		loginLabel?.text					= "Log in if you want captured data sent to the Maestro server"
		
		let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.mDismissKeyboard (_:)))
		self.view.addGestureRecognizer(tapGesture)
    }
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		self.navigationController?.navigationBar.isHidden	= true

		gblMaestroSDK.loginSuccessful = {
			self.dismissHUD()
			gblLog.v("loginSuccessful")
			if let loginF = self.loginField, let passwordF = self.passwordField {
				loginF.text	= ""
				passwordF.text = ""
			}
			
			gblLoggedIn	= true
			//self.noActionAlert("Woot!", message: "Gonna do a transition, sparky!")
			self.performSegue(withIdentifier: "loggedInSegue", sender: self)
		}
		
		gblMaestroSDK.loginFailed = { error in
			self.dismissHUD()
			gblLog.e ("loginFailed: \(error)")
			if let errorText = error["Error"] {
				self.noActionAlert("Login Error", message: "\(errorText)")
			}
			else if let errorText = error["message"] {
				self.noActionAlert("Login Error", message: "\(errorText)")
			}
			else {
				self.noActionAlert("Login Error - cannot parse", message: "\(error)")
			}
		}
	}
    
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	@IBAction internal func loginButtonTapped() {
		mLogin()
	}
	
	@IBAction internal func bypassButtonTapped() {
		gblLoggedIn	= false
		self.performSegue(withIdentifier: "loggedInSegue", sender: self)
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

// MARK: Private
extension LoginViewController {
	
	@objc internal func mDismissKeyboard (_ sender: UITapGestureRecognizer) {
		loginField?.resignFirstResponder()
		passwordField?.resignFirstResponder()
	}
	
	internal func mLogin() {
		if let loginF = loginField, let passwordF = passwordField {
			loginF.resignFirstResponder()
			passwordF.resignFirstResponder()
			
			if ((loginF.text == "") || (passwordF.text == "")) {
				self.noActionAlert("Error", message: "Login or Password field is blank")
			}
			else {
				if let loginT = loginF.text, let passwordT = passwordF.text {
					showHUD("Logging in...")
					gblMaestroSDK.login(email: "Cimcrook+victor@gmail.com", password: "Victor321!")
					//gblMaestroSDK.login(email: loginT, password: passwordT)
				}
				else {
					self.noActionAlert("Error", message: "Could not get text out of login or passowrd field.  Check your code, man!")
				}
			}
		}
		else {
			self.noActionAlert("Error", message: "Cannot find the login / password fields.  Check your code, man!")
		}
	}
	
}

// MARK: Text Field Delegate
extension LoginViewController: UITextFieldDelegate {
	func textFieldShouldReturn(_ textField: UITextField) -> Bool {   //delegate method
		
		switch (textField.tag) {
		case 0:
			if (passwordField?.text == "") { passwordField?.becomeFirstResponder() }
			else { mLogin() }
		case 1:
			textField.resignFirstResponder()
			mLogin()
		default: break
		}
		return true
	}
	
	func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
		switch (textField.tag) {
		case 0: break
		case 1:
			textField.text = ""
		default: break
		}
		return true
	}
}

