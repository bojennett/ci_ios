//
//  AppDelegate.swift
//  CIFrameworkSampleApp
//
//  Created by Bill Johnson on 2/16/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit
import CICommonDeviceSDK
import CIMaestroSDK

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
	
	fileprivate var _data1	= Data()
	fileprivate var _data2	= Data()
	
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplicationLaunchOptionsKey: Any]?) -> Bool {
		gblLog					= Log()
		gblLoggedIn				= false
		
		gblMaestroSDK			= CIMaestroSDK(baseURL: "https://mobileauth-qa-hhmaestro-com.azurewebsites.net", version: "Big Test App 1.0", identifier: "My Identifier")
		gblMaestroSDK.v			= { value, file, function, line in gblLog.v(value!, file, function, line) }
		gblMaestroSDK.d			= { value, file, function, line in gblLog.d(value!, file, function, line) }
		gblMaestroSDK.i			= { value, file, function, line in gblLog.i(value!, file, function, line) }
		gblMaestroSDK.w			= { value, file, function, line in gblLog.w(value!, file, function, line) }
		gblMaestroSDK.e			= { value, file, function, line in gblLog.e(value!, file, function, line) }

		gblCommonDeviceSDK		= CIDeviceSDK()
		gblCommonDeviceSDK.v	= { value, file, function, line in gblLog.v(value!, file, function, line) }
		gblCommonDeviceSDK.d	= { value, file, function, line in gblLog.d(value!, file, function, line) }
		gblCommonDeviceSDK.i	= { value, file, function, line in gblLog.i(value!, file, function, line) }
		gblCommonDeviceSDK.w	= { value, file, function, line in gblLog.w(value!, file, function, line) }
		gblCommonDeviceSDK.e	= { value, file, function, line in gblLog.e(value!, file, function, line) }
		
        return true
    }

    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }


}

