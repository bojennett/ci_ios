//
//  ZoomSDKMeetingSettings.h
//  ZoomSDK
//
//  Created by Robust Hu on 7/2/15.
//  Copyright (c) 2015 Zoom Video Communications, Inc. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ZoomSDKMeetingSettings : NSObject

/**
 * To check whether client join meeting with Internet audio or not
 *
 * @return YES if auto connect internet audio, or return NO.
 */
- (BOOL)autoConnectInternetAudio;

/**
 * Set the option of auto connect internet audio.
 *
 * @param connected, the option value.
 */
- (void)setAutoConnectInternetAudio:(BOOL)connected;

/**
 * To check whether client will mute internet audio after joined meeting or not
 *
 * @return YES if muted audio, or return NO.
 */
- (BOOL)muteAudioWhenJoinMeeting;

/**
 * Set the option of mute audio after joined meeting.
 *
 * @param muted, the option value.
 */
- (void)setMuteAudioWhenJoinMeeting:(BOOL)muted;

/**
 * To check whether client will mute video after joined meeting or not
 *
 * @return YES if muted video, or return NO.
 */
- (BOOL)muteVideoWhenJoinMeeting;

/**
 * Set the option of mute video after joined meeting.
 *
 * @param muted, the option value.
 */
- (void)setMuteVideoWhenJoinMeeting:(BOOL)muted;

/**
 * To check whether client disabled Driving Mode or not
 *
 * @return YES if disabled, or return NO.
 */
- (BOOL)driveModeDisabled;

/**
 * Set the option of disabled Driving mode in meeting.
 *
 * @param disabled, the option value.
 */
- (void)disableDriveMode:(BOOL)disabled;

/**
 * To check whether client disabled Call In or not
 *
 * @return YES if disabled, or return NO.
 */
- (BOOL)callInDisabled;

/**
 * Set the option of disabled Call In in meeting.
 *
 * @param disabled, the option value.
 */
- (void)disableCallIn:(BOOL)disabled;

/**
 * To check whether client disabled Call Out or not
 *
 * @return YES if disabled, or return NO.
 */
- (BOOL)callOutDisabled;

/**
 * Set the option of disabled Call Out in meeting.
 *
 * @param disabled, the option value.
 */
- (void)disableCallOut:(BOOL)disabled;

@end
