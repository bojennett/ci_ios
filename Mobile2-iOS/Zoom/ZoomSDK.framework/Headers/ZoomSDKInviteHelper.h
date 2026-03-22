//
//  ZoomSDKInviteHelper.h
//  ZoomSDK
//
//  Created by Robust Hu on 7/29/15.
//  Copyright (c) 2015 Zoom Video Communications, Inc. All rights reserved.
//

#import <Foundation/Foundation.h>

/**
 * ZoomSDKInviteHelper is class which used to get/set some settings in meeting.
 */
@interface ZoomSDKInviteHelper : NSObject

/**
 * To get the ongoing meeting number
 */
@property (retain, nonatomic, readonly) NSString *meetingID;

/**
 * To get the join URL of ongoing meeting
 */
@property (retain, nonatomic, readonly) NSString *joinMeetingURL;

/**
 * To get the meeting password
 */
@property (retain, nonatomic, readonly) NSString *meetingPassword;

/**
 * To get the raw meeting password
 */
@property (retain, nonatomic, readonly) NSString *rawMeetingPassword;

/**
 * To get the invite email subject
 */
@property (retain, nonatomic, readonly) NSString *inviteEmailSubject;

/**
 * To get the invite email content
 */
@property (retain, nonatomic, readonly) NSString *inviteEmailContent;

/**
 * To enable customize meeting invitation for Partner
 *
 * *Note*: If set customizeInvite to YES, partner can customize the view controller of Invitation.
 */
@property (assign, nonatomic) BOOL customizeInvite;

/**
 * To set the name of invite participant view controller
 */
@property (retain, nonatomic) NSString *inviteVCName;

/**
 * To customize the content of invite SMS
 */
@property (retain, nonatomic) NSString *inviteSMS;

/**
 * To enable Copy URL
 *
 * *Note*: If set disableCopyURL to YES, the "Copy URL" menu will not be displayed in Invite item; if set to NO, partner can customize the content of Copy URL.
 */
@property (assign, nonatomic) BOOL disableCopyURL;

/**
 * To customize the content of Copy URL
 */
@property (retain, nonatomic) NSString *inviteCopyURL;

/**
 * Returns the instance of ZoomSDKInviteHelper
 */
+ (ZoomSDKInviteHelper*)sharedInstance;

@end
