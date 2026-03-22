//
//  AppDelegate.swift
//  CIFrameworkSampleApp
//
//  Created by Bill Johnson on 2/16/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit
import CICommonDeviceSDK
//import CIMaestroSDK

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
	
	fileprivate var _data1	= Data()
	fileprivate var _data2	= Data()
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
    internal var crc_table: [UInt32] = {
        (0...255).map { i -> UInt32 in
            (0..<8).reduce(UInt32(i), { c, _ in
                (c % 2 == 0) ? (c >> 1) : (0xEDB88320 ^ (c >> 1))
            })
        }
    }()
	
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplicationLaunchOptionsKey: Any]?) -> Bool {
		log					= Log()
		
		gblSDK		= CIDeviceSDK()
		gblSDK?.weight				= 100.0
		gblSDK?.height				= 50.1
		gblSDK?.targetState			= .steps
		gblSDK?.target				= 4000.0
		gblSDK?.v	= { value, file, function, line in log?.v(value!, file, function, line) }
		gblSDK?.d	= { value, file, function, line in log?.d(value!, file, function, line) }
		gblSDK?.i	= { value, file, function, line in log?.i(value!, file, function, line) }
		gblSDK?.w	= { value, file, function, line in log?.w(value!, file, function, line) }
		gblSDK?.e	= { value, file, function, line in log?.e(value!, file, function, line) }
		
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

