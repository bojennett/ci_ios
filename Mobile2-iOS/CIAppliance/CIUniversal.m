#define ISO_DATEFORMAT_LENGTH 24

#import "CIButton.h"
#import <sys/utsname.h>

@implementation CIUniversal

+ (NSString*) appVersion
{
    return [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
}

+ (NSString*) longVersion
{
return [NSString stringWithFormat:NSLocalizedString(@"Version %@", nil), [self appVersion]];
}

+ (NSString*) shortVersion
{
    return [NSString stringWithFormat:@"v%@",[self appVersion]];
}

+ (NSString*)devicePlatformName
{
    struct utsname systemInfo;
    
    uname(&systemInfo);
    
    NSString* code = [NSString stringWithCString:systemInfo.machine
                                        encoding:NSUTF8StringEncoding];
    
    static NSDictionary* deviceNamesByCode = nil;
    
    if (!deviceNamesByCode) {
        
        deviceNamesByCode = @{@"i386"      :@"Simulator 32 bit",
                              @"x86_64"    :@"Simulator 64 bit",
                              @"iPod1,1"   :@"iPod Touch",      // (Original)
                              @"iPod2,1"   :@"iPod Touch",      // (Second Generation)
                              @"iPod3,1"   :@"iPod Touch",      // (Third Generation)
                              @"iPod4,1"   :@"iPod Touch",      // (Fourth Generation)
                              @"iPhone1,1" :@"iPhone",          // (Original)
                              @"iPhone1,2" :@"iPhone",          // (3G)
                              @"iPhone2,1" :@"iPhone",          // (3GS)
                              @"iPad1,1"   :@"iPad",            // (Original)
                              @"iPad2,1"   :@"iPad 2",          //
                              @"iPad2,4"   :@"iPad 2",          // (new 35nm A5 iPad 2 that replaces iPad2,1)
                              @"iPad3,1"   :@"iPad",            // (3rd Generation)
                              @"iPhone3,1" :@"iPhone 4",        // (GSM)
                              @"iPhone3,3" :@"iPhone 4",        // (CDMA/Verizon/Sprint)
                              @"iPhone4,1" :@"iPhone 4S",       //
                              @"iPhone5,1" :@"iPhone 5",        // (model A1428, AT&T/Canada)
                              @"iPhone5,2" :@"iPhone 5",        // (model A1429, everything else)
                              @"iPad3,4"   :@"iPad",            // (4th Generation)
                              @"iPad2,5"   :@"iPad Mini",       // (Original)
                              @"iPhone5,3" :@"iPhone 5c",       // (model A1456, A1532 | GSM)
                              @"iPhone5,4" :@"iPhone 5c",       // (model A1507, A1516, A1526 (China), A1529 | Global)
                              @"iPhone6,1" :@"iPhone 5s",       // (model A1433, A1533 | GSM)
                              @"iPhone6,2" :@"iPhone 5s",       // (model A1457, A1518, A1528 (China), A1530 | Global)
                              @"iPhone7,1" :@"iPhone 6 Plus",   //
                              @"iPhone7,2" :@"iPhone 6",        //
                              @"iPad4,1"   :@"iPad Air",        // 5th Generation iPad (iPad Air) - Wifi
                              @"iPad4,2"   :@"iPad Air",        // 5th Generation iPad (iPad Air) - Cellular
                              @"iPad4,4"   :@"iPad Mini",       // (2nd Generation iPad Mini - Wifi)
                              @"iPad4,5"   :@"iPad Mini"        // (2nd Generation iPad Mini - Cellular)
                              };
    }
    
    NSString* deviceName = [deviceNamesByCode objectForKey:code];
    
    if (!deviceName) {
        // Not found on database. At least guess main device type from string contents:
        
        if ([code rangeOfString:@"iPod"].location != NSNotFound) {
            deviceName = [NSString stringWithFormat:@"iPod Touch (%@)", code];
        }
        else if([code rangeOfString:@"iPad"].location != NSNotFound) {
            deviceName = [NSString stringWithFormat:@"iPad (%@)", code];
        }
        else if([code rangeOfString:@"iPhone"].location != NSNotFound){
            deviceName = [NSString stringWithFormat:@"iPhone (%@)", code];
        }
        else {
            deviceName = [NSString stringWithFormat:@"Unknown (%@)", code];
        }
    }
    
    return deviceName;
}

+ (NSString *)urlDecodeSymbolConvert:(NSString *)input
{
    NSMutableString *outputStr = [NSMutableString stringWithString:input];
    [outputStr replaceOccurrencesOfString:@"+"
                               withString:@" "
                                  options:NSLiteralSearch
                                    range:NSMakeRange(0, [outputStr length])];
    
    return [outputStr stringByRemovingPercentEncoding];
}

+ (NSURL *)buildContentUrl:(NSString*)sourceMediaFilePath assetRootPath:(NSString*)assetRootPath
{
    return [self buildContentUrl:sourceMediaFilePath assetRootPath:assetRootPath withExt:nil];
}

+ (NSURL *)buildContentUrl:(NSString*)sourceMediaFilePath assetRootPath:(NSString*)assetRootPath withExt:(NSString*)ext
{
    NSString* fileName = [[sourceMediaFilePath componentsSeparatedByString:@"\\"] lastObject];
    if (ext.length > 0) {
        fileName = [fileName stringByAppendingString:ext];
    }
    NSString *contentBaseUrl = [CISettings contentBaseUrl];
    NSArray *components = [NSArray arrayWithObjects:contentBaseUrl, assetRootPath, fileName, nil];
    NSString *path = [NSString pathWithComponents:components];
    DLog(@"path: %@", path);
    return [NSURL URLWithString:[path stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
}

@end

@implementation NSDate(Helpers1)

+ (NSString*) validateISODateFormat:(NSString*)dateString
{
    static NSString* millisecondSuffix = @".000Z";
    
    if(dateString.length < ISO_DATEFORMAT_LENGTH)
    {
        NSInteger tailCount = ISO_DATEFORMAT_LENGTH - dateString.length + 1; // With the 'Z'
        
        NSString* tail = [millisecondSuffix substringFromIndex:millisecondSuffix.length - tailCount];
        
        dateString = [[dateString substringToIndex:dateString.length - 1] stringByAppendingString:tail];
    }
    
    return dateString;
}

+ (NSDateFormatter*) utcDateFormatter
{
     return [self dateFormatterWithTimeZone:[NSTimeZone timeZoneWithName:@"UTC"]];
}

+ (NSDateFormatter*) localDateFormatter
{
    return [self dateFormatterWithTimeZone:[NSTimeZone defaultTimeZone]];
}

+ (NSDateFormatter*) dateFormatterWithTimeZone:(NSTimeZone*)timeZone
{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setTimeZone:timeZone];
    [formatter setDateFormat:@"yyyy-MM-dd'T'HH:mm:ss.SSSXXX"];
    //[formatter setDateFormat:@"MM/dd/yyyy HH:mm:ss"];
    return formatter;
}

+ (NSDate *) dateFromString1:(NSString *)inputString
{
    // For somehow reason, the format of inputString has 0-3 milliseconds
    // To make it simple, here try to make it with 3 milliseconds by appending 0 to the end.
    // inputString = [self validateISODateFormat:inputString];
    
    NSDateFormatter *formatter = [self dateFormatter1WithTimeZone:[NSTimeZone defaultTimeZone]];
    
    NSDate* date = [formatter dateFromString:inputString];
    
    return date;
}
+ (NSDateFormatter*) dateFormatter1WithTimeZone:(NSTimeZone*)timeZone
{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setTimeZone:timeZone];
    //[formatter setDateFormat:@"yyyy-MM-dd'T'HH:mm:ss.SSSXXX"];
    [formatter setDateFormat:@"MM/dd/yyyy HH:mm:ss"];
    return formatter;
}

+ (NSDate *) dateFromString:(NSString *)inputString
{
    // For somehow reason, the format of inputString has 0-3 milliseconds
    // To make it simple, here try to make it with 3 milliseconds by appending 0 to the end.    
    // inputString = [self validateISODateFormat:inputString];
    
    NSDateFormatter *formatter = [self utcDateFormatter];
    
    NSDate* date = [formatter dateFromString:inputString];

    return date;
}

+ (NSString *) stringFromDate:(NSDate *)inputDate
{
    return [self stringFromDate:inputDate dateFormatter:[self utcDateFormatter]];
}

+ (NSString *) stringFromDate1:(NSDate *)inputDate
{
    return [self stringFromDate:inputDate dateFormatter:[self dateFormatter1WithTimeZone:[NSTimeZone defaultTimeZone]]];
}

+ (NSString *) stringFromDate:(NSDate *)inputDate dateFormatter:(NSDateFormatter*)formatter
{
    NSString* dateString = [formatter stringFromDate:inputDate];
    
    return dateString;
}

+ (NSString*) getMMYYYY:(NSString*)mmYY
{
    // Assume that input is in correct format MMYY
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    unsigned unitFlags = NSCalendarUnitYear | NSCalendarUnitMonth;
    NSDateComponents* nowComp = [calendar components:unitFlags fromDate:[NSDate date]];
    
    NSString* year = [[[NSString stringWithFormat:@"%ld", (long)nowComp.year] substringToIndex:2] stringByAppendingString:[mmYY substringFromIndex:2]];
    NSString* month = [mmYY substringToIndex:2];
    
    return [NSString stringWithFormat:@"%@/%@", month, year];
}

+ (NSString*) flexibleDateStringFromDate:(NSDate *)date
{
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    unsigned unitFlags = NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitWeekOfMonth | NSCalendarUnitDay;
    NSDateComponents* nowComps = [calendar components:unitFlags fromDate:[NSDate date]];
    
    NSDateComponents* inputComps = [calendar components:unitFlags fromDate:date];
    
    // Check if earlier than 6 months
    BOOL earlierThan6Months = NO;
    if((nowComps.year - inputComps.year > 1)
       || ((nowComps.year - inputComps.year == 1) && (12 + nowComps.month - inputComps.month > 6))
       || ((nowComps.year == inputComps.year) && (nowComps.month - inputComps.month > 6)))
        earlierThan6Months = YES;
    
    if(!earlierThan6Months){
        
        if(nowComps.weekOfYear == inputComps.weekOfYear){
            if(nowComps.day == inputComps.day){
                [formatter setDateFormat:@"hh:mm a"];
            }
            else{
                [formatter setDateFormat:@"EEE"];
            }
        }
        else{
            [formatter setDateFormat:@"MMM dd"];
        }
    }
    else{
        [formatter setDateFormat:@"MM/dd/yy"];
    }
    
    return [formatter stringFromDate:date];
}

+ (BOOL) isToday:(NSDate*)date
{
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    unsigned unitFlags = NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay;
    NSDateComponents* todayComps = [calendar components:unitFlags fromDate:[NSDate date]];
    
    NSDate* todayStart = [calendar dateFromComponents:todayComps];
    NSDate* todayEnd = [todayStart dateByAddingTimeInterval:60*60*24];
    
    BOOL isToday = ([todayStart compare:date] == NSOrderedAscending) && ([date compare:todayEnd] == NSOrderedAscending);
    
    return isToday;
}

+ (BOOL) isHourOnly:(NSDate*)date
{
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    unsigned unitFlags = NSCalendarUnitMinute;
    NSDateComponents* comps = [calendar components:unitFlags fromDate:date];
    

    BOOL isHourOnly = comps.minute == 0;
    
    return isHourOnly;
}

+ (NSString*) shortTimeStringFromDate:(NSDate*)date
{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];

    NSLocale *currentLocale = [NSLocale currentLocale];  // get the current locale.

    NSString *countryCode = [currentLocale objectForKey:NSLocaleCountryCode];
    if ([countryCode isEqualToString:@"ES"])
    {
        
        
        if ([NSDate isToday:date]) {
            [dateFormatter setDateFormat:@"h:mm a"];
        }
        else {
            [dateFormatter setDateFormat:@"dd/MM h:mm a"];
        }
        
    }
    else
    {
        if ([NSDate isToday:date]) {
            [dateFormatter setDateFormat:@"h:mm a"];
        }
        else {
            [dateFormatter setDateFormat:@"MM/dd h:mm a"];
        }

    }
    
    return [dateFormatter stringFromDate:date];
}

+ (double) localUtcOffset
{
    return ([[NSTimeZone systemTimeZone] secondsFromGMT] / 3600.0);
}

+ (NSString*) localUtcOffsetHMS
{
    double utcOffset = [[NSTimeZone systemTimeZone] secondsFromGMT];
    int inputSeconds = fabs(utcOffset);
    int hours =  inputSeconds / 3600;
    int minutes = (inputSeconds - hours * 3600) / 60;
    int seconds = inputSeconds - hours * 3600 - minutes * 60;
    return [NSString stringWithFormat:@"%@%.2d:%.2d:%.2d", (utcOffset < 0) ? @"-" : @"", hours, minutes, seconds];
}

@end

@implementation NSString(Boolean)

+ (NSString*) trueFalseStringFromBoolean:(BOOL) aBool
{
    return aBool? @"true" : @"false";
}

@end

@implementation NSNumber(NSString)

+ (NSNumber*) numberFromString:(NSString*)string
{
    NSNumberFormatter *f = [[NSNumberFormatter alloc] init];
    f.numberStyle = NSNumberFormatterDecimalStyle;
    return [f numberFromString:string];
}

@end

@implementation UITextField(Selection)

- (NSRange) selectedRange
{
    UITextPosition* beginning = self.beginningOfDocument;
    
    UITextRange* selectedRange = self.selectedTextRange;
    UITextPosition* selectedStart = selectedRange.start;
        UITextPosition* selectedEnd = selectedRange.end;
    
    const NSInteger location = [self offsetFromPosition:beginning toPosition:selectedStart];
    const NSInteger length = [self offsetFromPosition:selectedStart toPosition:selectedEnd];
    
    return NSMakeRange(location, length);
    
}

@end
