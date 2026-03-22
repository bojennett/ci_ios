//
//  CIAlertSoundPlayer.m
//  CIAppliance
//
//  Created by Di Chen on 10/17/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIAlertSoundPlayer.h"
#import <AVFoundation/AVFoundation.h>

@implementation CIAlertSoundPlayer

static AVAudioPlayer* player = nil;
static NSTimer* timerLastPlay = nil;

+(void)initialize{
    player = nil;
    timerLastPlay = nil;
}

+ (void) play:(NSString*)fileName
{
    @try {
        
        // Do not play any sound if silent period is in effect.
        if ([CISettings isSilentPeriod:[NSDate date]]) {
            DLog(@"***** Silent period in effect - ignoring: %@", fileName);
            return;
        }
        
        if (timerLastPlay) {
            return;
        }
        
        DLog(@"***** About to play sound: %@", fileName);
        if (player && [player isPlaying]) {
            [player stop];
            player = nil;
        }
        
        
        NSString* filePath = [[NSBundle mainBundle] pathForResource:fileName ofType:@"wav"];
        
        NSData* data = [NSData dataWithContentsOfFile:filePath];
        
        NSError* error;
        player = [[AVAudioPlayer alloc] initWithData:data error:&error];
        
        if(player){
            [player play];
            //[self startLastPlayTimer];
        }
    }
    @catch (NSException *exception) {
        //(@"Exception: %@", exception);
        [Flurry logError:@"CIAlertSoundPlayer play" message:@"Exception" exception:exception];
    }
    @finally {
    }
}

+ (void) stop
{
    if(player){
        [player stop];
        player = nil;
    }
}

+ (void) play
{
    if([self shouldPlay]) {
        AudioServicesPlayAlertSound(1002);
        [self startLastPlayTimer];
    }
}

+ (BOOL) shouldPlay
{
    // Do not play any sound if silent period is in effect.
    if (timerLastPlay || [CISettings isSilentPeriod:[NSDate date]]) {
        DLog(@"***** Silent period in effect");
        return NO;
    }
    
    return YES;
}

+ (void) startLastPlayTimer
{
    timerLastPlay = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(onLastPlayTimer:) userInfo:nil repeats:NO];
}

+ (void) onLastPlayTimer:(NSTimer*)timer
{
    timerLastPlay = nil;
}

@end
