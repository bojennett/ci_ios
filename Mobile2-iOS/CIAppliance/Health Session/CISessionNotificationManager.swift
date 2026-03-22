//
//  CISessionNotificationManager.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/25/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation

class CISessionNotificationManager : NSObject {
	
	/**
		Clears old session related notifications and sets up notifications for current list of 
		upcoming sessions.
	*/
	static func syncSessionNotficationsWithUpcomingCalendarEventOccurrences(items: [CICalendarEventOccurrence])
	{
		assert(!NSThread.isMainThread(), "Refusing to block main thread for syncing session notifications")

		objc_sync_enter(CIHealthSessionManager.sharedManager)
		defer {
			objc_sync_exit(CIHealthSessionManager.sharedManager)
		}
		
		// We're only allowed to set 64 notifications, but realisitically, we sync data frequently enough that we don't need to hog them all.
		var allowedNotifications = 32

		var startNotifications = [String: UILocalNotification]()
		var endNotifications = [String: UILocalNotification]()
        
        print("Notification items - \(items)")

		if let notifications = UIApplication.sharedApplication().scheduledLocalNotifications {
			
			for notification in notifications {
				
				if let type = notification.userInfo?[REMINDER_INFO_KEY_TYPE] as? String,
					let calendarId = notification.userInfo?[REMINDER_INFO_KEY_CALENDAR_ID] as? String {
						
					if type == REMINDER_TYPE_START {
						
						startNotifications[calendarId] = notification
					} else if type == REMINDER_TYPE_EXPIRED {
						
						endNotifications[calendarId] = notification
					}
				}
			}
		}
		
		for item in items {
			
			if let startDate = item.scheduleDate {

				// Check if notification is already set up
				if let _ = startNotifications[item.identifier!] {

					print ("Found existing start notification for \(item.identifier)")
					//startNotifications.removeValueForKey(item.calendarItemId)

				} else if allowedNotifications > 0 {
                    
                    var notificationScheduledforitem = "false"
                    
                    for (info,notification) in endNotifications{
                        
                        if (((notification.userInfo?["ExpireDate"]! as! NSDate)).compare(item.expirationDate!)  == NSComparisonResult.OrderedSame && notification.userInfo?["name"] as? String == item.name) {
                            print("Duplicate")
                            notificationScheduledforitem = "true"
                            break;
                        }
                        
                    }
                    if notificationScheduledforitem == "false" {
                        if !CISettings.isSilentPeriod(startDate) && startDate.compare(NSDate()) != .OrderedAscending {
                            
                            allowedNotifications -= 1
                            setupStartNotificationForItem(item)
                            
                        }

                    }
				}
			}
			
			if let endDate = item.expirationDate {
				
				// Check if notification is already set up
				if let _ = endNotifications[item.identifier!] {

                    print ("Found existing end notification for \(item.identifier)")
					//endNotifications.removeValueForKey(item.calendarItemId)
					
				} else if allowedNotifications > 0 {
                    
                    var notificationScheduledforitem = "false"
                    
                    for (info,notification) in endNotifications{

                        if (((notification.userInfo?["ExpireDate"]! as! NSDate)).compare(item.expirationDate!)  == NSComparisonResult.OrderedSame && notification.userInfo?["name"] as? String == item.name) {
                            notificationScheduledforitem = "true"
                            break;
                        }
                    
                    }
                    if notificationScheduledforitem == "false" {
                        if !CISettings.isSilentPeriod(endDate) && endDate.compare(NSDate()) != .OrderedAscending {
                            
                            allowedNotifications -= 1
                            setupEndNotificationForItem(item)
                            
                        } else {
                            print ("Not scheduling end notification with silent:\(CISettings.isSilentPeriod(endDate)) and order:\(endDate.compare(NSDate())) for \(endDate)")
                        }

                    }
				}
			}
			
			// TODO: Handle removing notifications left in startNotifications and endNotifications for deleted cal items?
			
			// TODO: Handle other types of notifications: REMINDER_TYPE_COMPLETE and REMINDER_TYPE_DUE for HHM-79
			// TODO: Handle recurring nag notifications?
		}
	}
    
    /*
     Set up the notification for the default health session
     */
    static func syncSessionNotficationsWithUpcomingDefaultSessions(items: [DefaultHealthSession])
    {
        assert(!NSThread.isMainThread(), "Refusing to block main thread for syncing session notifications")
        
        objc_sync_enter(CIHealthSessionManager.sharedManager)
        defer {
            objc_sync_exit(CIHealthSessionManager.sharedManager)
        }
        
        let defaultsession = items[0]
        self.setupStartNotificationForDefaultSession(defaultsession)
    }
    
    /*
     Setup the start notification for default session
     */
    static func setupStartNotificationForDefaultSession(item: DefaultHealthSession!) {
        
        let sessionName = item.sessionName
        let message = NSLocalizedString("Your Health Session is now available.", comment: "")
        
        let userInfo:[String : AnyObject] = [
            REMINDER_INFO_KEY_CALENDAR_ID : item.defaultSessionId,
            REMINDER_INFO_KEY_TYPE : REMINDER_TYPE_START,
            REMINDER_INFO_KEY_FIRE_DATE : NSDate(),
            ]
        
        let userdefaults = NSUserDefaults.standardUserDefaults()
        
        let notified = userdefaults.valueForKey(sessionName!)
        
        if notified != nil {
            print("notification already played")
        }
        else{
            userdefaults.setValue(NOTIFIED_DEFAULT_SESSION, forKey: sessionName!)
            print("Scheduling START reminder: \(userInfo) ")
            scheduleLocalNotification(message, date:NSDate(), info:userInfo, playSound:true)
        }
    }

    

	/**
		Sets up notifications for start times of current list of upcoming sessions.
	
		- Parameter session: Health Session to setup start notifictions for.
	*/
	static func setupStartNotificationForItem(item: CICalendarEventOccurrence!) {

		if let date = item.scheduleDate {
			
			let sessionName = CISettings.sessionName()
			let message = "Your Health Session is now available."
			
            if item.expirationDate != nil {
                let userInfo:[String : AnyObject] = [
                    REMINDER_INFO_KEY_CALENDAR_ID : item.identifier!,
                    REMINDER_INFO_KEY_TYPE : REMINDER_TYPE_START,
                    REMINDER_INFO_KEY_FIRE_DATE : date,
                    REMINDER_INFO_KEY_EXPIRE_DATE : item.expirationDate!,
                    REMINDER_INFO_KEY_PROGRAM_NAME : item.name!
                    ]
                print("Scheduling START reminder: \(userInfo) ")
                
                scheduleLocalNotification(message, date:date, info:userInfo, playSound:true)
            }
            else
            {
                let userInfo:[String : AnyObject] = [
                    REMINDER_INFO_KEY_CALENDAR_ID : item.identifier!,
                    REMINDER_INFO_KEY_TYPE : REMINDER_TYPE_START,
                    REMINDER_INFO_KEY_FIRE_DATE : date,
                    REMINDER_INFO_KEY_PROGRAM_NAME : item.name!
                    ]
                print("Scheduling START reminder: \(userInfo) ")
                
                scheduleLocalNotification(message, date:date, info:userInfo, playSound:true)

            }
		}
	}
	
	/**
		Sets up notifications for end times of current list of upcoming sessions.
	
		- Parameter session: Health Session to setup end notifications for.
	*/
	static func setupEndNotificationForItem(item: CICalendarEventOccurrence!) {
		
		if let date = item.expirationDate as NSDate? {
			
			//let sessionName = CISettings.sessionName()
			let message = NSLocalizedString("Your Health Session is now expired.", comment: "")
			
			let userInfo:[String : AnyObject] = [
				REMINDER_INFO_KEY_CALENDAR_ID : item.identifier!,
				REMINDER_INFO_KEY_TYPE : REMINDER_TYPE_EXPIRED,
				REMINDER_INFO_KEY_FIRE_DATE : date,
				REMINDER_INFO_KEY_EXPIRE_DATE : date,
				REMINDER_INFO_KEY_PROGRAM_NAME : item.name!

			]

			print("Scheduling END reminder: \(userInfo) ")
			scheduleLocalNotification(message, date:date, info:userInfo, playSound:false)
		}
	}
	
	private static func scheduleLocalNotification(message:String, date:NSDate, info:[String : AnyObject], playSound:Bool) {
		let ln = UILocalNotification()
		ln.fireDate = date
		ln.timeZone = NSTimeZone.defaultTimeZone()
		if playSound {
			ln.soundName = UILocalNotificationDefaultSoundName
		}
		ln.alertAction = "View"
		ln.alertBody = message
		ln.userInfo = info

		//NSLog("Scheduling session notification \(ln)")
		UIApplication.sharedApplication().scheduleLocalNotification(ln)
	}
	
	/**
		Handles incoming session related notifications.
	
		- Parameter notification: The incoming local notification.
		- Parameter navigationController: The navigation controller to act within.
	*/
	static func handleNotification(notification:UILocalNotification!, navigationController:UINavigationController!) {
		CLSLogv("Received Notification: %@", getVaList([notification]))
		
		if let type = notification.userInfo?[REMINDER_INFO_KEY_TYPE] as? String {
			if type == REMINDER_TYPE_START {
				CIAlertSoundPlayer.play()
				CIHealthSessionManager.sharedManager.notifyDataChanged()
			} else if type == REMINDER_TYPE_EXPIRED {
				// Expired notifications are just to notify the UI to update
				UIApplication.sharedApplication().cancelLocalNotification(notification)
			}
			
			// TODO: Handle other types of notifications: REMINDER_TYPE_COMPLETE and REMINDER_TYPE_DUE for HHM-79
		}
	}
}
