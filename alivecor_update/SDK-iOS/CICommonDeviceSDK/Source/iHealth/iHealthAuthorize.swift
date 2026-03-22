//
//  iHealthCommon.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A Bennett on 2/20/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class iHealthAuthorize {
	
	var failure			: ((_ error: String)->())?
	var success			: (()->())?
	
	internal var _isAuthorized	= false
	
	var isAuthorized	: Bool {
		return (_isAuthorized)
	}
	
	func go(_ filePath: String) {
		#if !targetEnvironment(simulator)
		_isAuthorized = false
		
		//let filePath	= Bundle.main.path(forResource: "com_careinnovations_iHealthThingy_ios", ofType: "pem")!
		do {
			let data	= try Data.init(contentsOf: URL(fileURLWithPath: filePath))
			log.v ("Did it!")
			
			IHSDKCloudUser.commandGetSDKUserInstance()?.commandSDKUserValidation(withLicense: data, userDeviceAccess: { (DeviceAccessArray) in
				log.v ("\nuserDeviceAccess:")
				for thisDevice in DeviceAccessArray! {
					log.v ("\(thisDevice)")
				}
			}, userValidationSuccess: { (result) in
				log.v ("\nuserValidationSuccess\n")
				self._isAuthorized = true
				self.success?()
			}, disposeErrorBlock: { (errorID) in
				log.v ("\ndisposeErrorBlock\n")
				
				switch (errorID) {
				case UserAuthen_InputError:			self.failure?("Input Error")
				case UserAuthen_CertificateExpired:	self.failure?("Certificate Expired")
				case UserAuthen_InvalidCertificate:	self.failure?("Invalid Certificate")
				case UserAuthen_RegisterSuccess: self.failure?("Register Success")
				case UserAuthen_LoginSuccess: self.failure?("Login Success")
				case UserAuthen_CombinedSuccess: self.failure?("The user is iHealth user as well, measurement via SDK has been activated, and the data from the measurement belongs to the user")
				case UserAuthen_TrySuccess: self.failure?("Testing without Internet connection succeeded")
				case UserAuthen_InvalidateUserInfo: self.failure?("Userid/clientID/clientSecret verification failed")
				case UserAuthen_SDKInvalidateRight: self.failure?("SDK has not been authorized")
				case UserAuthen_UserInvalidateRight: self.failure?("User has not been authorized")
				case UserAuthen_InternetError: self.failure?("Internet error, verification failed")
				case UserAuthen_AppSecretVerifySuccess: self.failure?("appsecrect is right")
				case UserAuthen_AppSecretVerifyFailed: self.failure?("appsecrect error")
				default: self.failure?("Unknown error: \(errorID)")
				}
			})
		}
		catch {
			log.e ("Could not do authorize")
			self.failure?("Could not load input file")
		}
		#endif
	}
}
