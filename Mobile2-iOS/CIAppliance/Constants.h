//
//  Constants.h
//  CIAppliance
//
//  Created by Di Chen on 9/9/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#ifndef CIAppliance_Constants_h
#define CIAppliance_Constants_h


#define HTTP_METHOD_GET @"GET"
#define HTTP_METHOD_POST @"POST"
#define HTTP_METHOD_PUT @"PUT"

#define TEXT_OK @"OK"
#define TEXT_CANCEL @"Cancel"

// Software version used for communications with the VCS server
#define MACHINE_SOFTWARE_VERSION    @"4.8.0"

//#define GET_PATIENT_DATA_SYNC_INTERVAL_SECONDS          1800
#define UPLOAD_MEASUREMENTS_INTERVAL_SECONDS            15
#define SUBMIT_SESSIONS_DELAY_SECONDS                   1
#define CALL_WAITING_TIMEOUT_SECONDS                    60
#define HOUSEKEEPING_TIMER_INTERVAL_SECONDS             30

#define ACTIVATION_SERVICE_URL_FORMAT   @"https://prov%ld.hcmsasp.com/Services/MachineActivation1.svc"
#define DEFAULT_MESSAGING_HUB_URL       @"https://messaginghub.azurewebsites.net"
#define DEFAULT_LIBRARY_URL_ORIGINAL    @"https://microsite.cihealthharmony.com"
#define DEFAULT_LIBRARY_URL_NEW         @"https://cimicrositeprd1.azurewebsites.net/index.html"
#define DEFAULT_CONTENT_BASE_URL        @"https://microsite.cihealthharmony.com"

#define DEFAULT_SESSION_NAME            NSLocalizedString(@"Health Session", @"")
#define DEFAULT_LIBRARY_BUTTON_TITLE    NSLocalizedString(@"Library >", @"")
#define LIBRARY_BUTTON_TITLE_FMT        NSLocalizedString(@"Browse the %@", @"")

#define ENTITY_CONNECTION_INFO @"CIConnectionInfo"
#define ENTITY_REMINDER @"CIReminder"
#define ENTITY_ACTION @"CIAction"
#define ENTITY_MEASUREMENT @"CIMeasurement"
#define ENTITY_MEASUREMENT_VALUE @"CIMeasurementValue"
#define ENTITY_HEALTH_SESSION @"CIHealthSession"
//#define ENTITY_PROTOCOL @"CIProtocol"
//#define ENTITY_PROTOCOL_STEP @"CIProtocolStep"
#define ENTITY_HEALTH_SESSION_ANSWER @"CIHealthSessionAnswer"
#define ENTITY_HEALTH_SESSION_ANSWER_STEP @"CIHealthSessionAnswerStep"
#define ENTITY_THRESHOLD @"CIThreshold"
#define ENTITY_ANSWER @"CIAnswer"
#define ENTITY_ANSWER_SET @"CIAnswerSet"
#define ENTITY_ANSWER_SET_ANSWER @"CIAnswerSetAnswer"

#define NOTIFICATION_DATA_UPDATED @"com.careinnovations.notification.dataUpdated"
#define NOTIFICATION_SESS_NOTE_UPDATE @"com.careinnovations.notification.sessionNoteUpdate"
//#define NOTIFICATION_CARING_NOTE_RECEIVED @"com.careinnovations.notification.caringNoteReceived"
#define NOTIFICATION_CONNECTION_STATE_CHANGED @"com.careinnovations.notification.connectionStateChanged"
#define NOTIFICATION_APP_DATA_RECEIVED @"com.careinnovations.notification.appDataReceived"
#define NOTIFICATION_HS_APP_DATA_RECEIVED @"com.careinnovations.notification.hsAppDataReceived"
#define NOTIFICATION_VIDEO_CALL_RECEIVED @"com.careinnovations.notification.videoCallReceived"
#define NOTIFICATION_APP_GOING_TO_BACKGROUND @"com.careinnovations.notification.appGoingToBackground"

#define KEY_CI_MESSAGE @"com.careinnovations.key.message"
#define KEY_SUGGESTION1 @"com.careinnovations.key.suggestion1"
#define KEY_SUGGESTION2 @"com.careinnovations.key.suggestion2"

//#define KEY_RECURRENT_SCHEDULE_DATE @"com.careinnovations.key.recurrentScheduleDate"
//#define KEY_ACTIVATION_DATE @"com.careinnovations.key.activationDate"

//#define KEY_VERSION_PATIENTDATA @"com.careinnovations.key.versionPatientData"
//#define KEY_VERSION_PROTOCOL @"com.careinnovations.key.versionProtocol"
//#define KEY_VERSION_ANSWERSET @"com.careinnovations.key.versionAnswerSet"
//#define KEY_VERSION_MACHINEDATA @"com.careinnovations.key.versionMachineData"

#define KEY_VITAL_WEIGHT @"com.careinnovations.key.vitalWeight"
#define KEY_VITAL_BLOODPRESSURE @"com.careinnovations.key.vitalBloodPressure"
#define KEY_VITAL_GLUCOSE @"com.careinnovations.key.vitalGlucose"
#define KEY_VITAL_OXYGEN @"com.careinnovations.key.vitalOxygen"
#define KEY_VITAL_TEMPERATURE @"com.careinnovations.key.vitalTemperature"
#define KEY_VITAL_PEAKFLOW @"com.careinnovations.key.vitalPeakFlow"
#define KEY_VITAL_PEDOMETER @"com.careinnovations.key.vitalPedometer"


// WCJ new for manual UOM
#define UOM_DISPLAY_KILO                @"Kg"
#define UOM_DISPLAY_DEGC                @"°C"
#define UOM_DISPLAY_MMOLL               @"mmol/L"
#define UOM_USERDEFAULT_KEY_WEIGHT      @"key_weight_default_uom"
#define UOM_USERDEFAULT_KEY_GLUCOSE     @"key_glucose_default_uom"
#define UOM_USERDEFAULT_KEY_TEMP        @"key_temperature_default_uom"
#define UOM_DEFAULT_UOM                 0



#define KEY_HUB_MESSAGING_URL                   @"com.careinnovations.key.hubUrl"
#define KEY_HUB_MESSAGING_ID                    @"com.careinnovations.key.hubId"
#define KEY_HUB_MESSAGING_SECRET                @"com.careinnovations.key.hubSecret"
#define KEY_LIBRARY_URL                         @"com.careinnovations.key.libraryUrl"
//#define KEY_CONFIG_LIBRARY_URL                  @"com.careinnovations.key.configLibraryUrl"
#define KEY_CONFIG_LIBRARY_URL                  @"com.careinnovations.key.configLibraryUrl"
#define KEY_CONTENT_BASE_URL                    @"com.careinnovations.key.contentBaseUrl"

#define KEY_IHEALTH_EMAIL                       @"com.careinnovations.key.iHealthEmail"
#define KEY_PATIENT_PIN_REQUIRED                @"com.careinnovations.key.patientPinRequired"
#define KEY_PATIENT_PIN                         @"com.careinnovations.key.patientPin"
#define KEY_SESSION_NAME                        @"com.careinnovations.key.sessionName"
#define KEY_LIBRARY_BUTTON_TITLE                @"com.careinnovations.key.libraryButtonTitle"
#define KEY_ANSWER_DELIMITER                    @"com.careinnovations.key.answerDelimiter"
#define KEY_DASHBOARD_FLAGS                     @"com.careinnovations.key.dashboardFlags"
#define KEY_NOTIFICATION_FLAGS                  @"com.careinnovations.key.notificationFlags"
#define KEY_START_REMINDER_INTERVAL             @"com.careinnovations.key.startReminderInterval"
#define KEY_COMPLETION_REMINDER_INTERVAL        @"com.careinnovations.key.completionReminderInterval"
#define KEY_SILENT_PERIOD_START                 @"com.careinnovations.key.silentPeriodStart"
#define KEY_SILENT_PERIOD_END                   @"com.careinnovations.key.silentPeriodEnd"
#define KEY_CUSTOMER_NUMBER                     @"com.careinnovations.key.customerNumber"
#define KEY_CUSTOMER_ID                         @"com.careinnovations.key.customeID"
#define KEY_CALL_WAITING_MEETINGID              @"com.careinnovations.key.callWaitingMeetingID"
#define KEY_CALL_WAITING_TIME                   @"com.careinnovations.key.callWaitingTime"
#define KEY_LAST_SESSION_MEASUREMENT_UID        @"com.careinnovations.key.lastSessionMeasurementUid"
#define KEY_HS_MEASUREMENT_RETRY_COUNT          @"com.careinnovations.key.HSMeasurementRetryCount"
#define KEY_IS_HS_READING_MEASUREMENT           @"com.careinnovations.key.isHSReadingMeasurement"

#define KEY_BLOOD_GLOOCOSE_APPLICATION			@"com.careinnovations.bloodGlucoseApplication"
#define KEY_LATEST_GLOOKO_MEASUREMENT			@"com.careinnovations.latestGlookoMeasurement"

#define EXECUTING_DEFAULT_SESSION               @"com.careinnovations.ongoingdefaultsession"
#define EXECUTING_DEFAULT_SESSION_NAME          @"com.careinnovations.defaultsessionname"

#define REMINDER_INFO_KEY_TYPE              @"Type"
#define REMINDER_INFO_KEY_REMINDER_UID      @"ReminderUid"
#define REMINDER_INFO_KEY_CALENDAR_ID       @"CalendarId"
#define REMINDER_INFO_KEY_PROTOCOL_ID       @"ProtocolId"
#define REMINDER_INFO_KEY_FIRE_DATE         @"FireDate"
#define REMINDER_INFO_KEY_EXPIRE_DATE       @"ExpireDate"
#define REMINDER_INFO_KEY_PROGRAM_NAME       @"name"

#define NOTIFIED_DEFAULT_SESSION            @"com.careinnovations.defaultsessionnotification"

#define REMINDER_TYPE_DUE                   @"D"
#define REMINDER_TYPE_START                 @"S"
#define REMINDER_TYPE_COMPLETE              @"C"
#define REMINDER_TYPE_EXPIRED				@"E"
#define REMINDER_TYPE_VIDEO_CALL            @"V"

#define INPUT_BUTTON_TEXT_DEVICE    @"Use Device"
#define INPUT_BUTTON_TEXT_MANUAL    @"Enter Manually"
#define HS_BUTTON_TEXT_NEXT_STEP    @"Next Step"

#define KEYCHAIN_ACCOUNT @"com.careinnovations.keyChain.account"
#define CACHE_ACTIVATION_BIRTHDATE @"com.careinnovations.CIAppliance.Cache.ActivationBirthDate"

#define DEFAULT_HTTPS_NETWORK_SPEED_KBPS    5000

#define DAYS_REMOVE_OLD_MEASUREMENTS_AFTER  30

#define KEY_STRING_DATE @"Date"

#define SETTING_PLAY_SOUND @"com.careinnovations.setting.playSound"

#define ERROR_MESSAGE_ACTIVATION_CODE_FORMAT @"The Activation Code entered does not appear to be valid."
#define ERROR_SUGGESTION1_ACTIVATION_CODE_FORMAT @"Please check your Activation Code and try again."
#define ERROR_SUGGESTION2_ACTIVATION_CODE_FORMAT @"If you receive this message again, please contact support."

#define ERROR_MESSAGE_CREDENTIALS_MATCH @"The system was unable to confirm Activation."
#define ERROR_SUGGESTION1_CREDENTIALS_MATCH @"Please check your Activation Code and re-enter your Birthdate."
#define ERROR_SUGGESTION2_CREDENTIALS_MATCH @"If you receive this message again, please contact support."
#define TITLE_NO_NETWORK                @"No Network Connection"
#define MESSAGE_OFFLINE_MEDIA @"There is currently no Internet access.  You may check your connection now or simply Tap Next to continue."
#define MESSAGE_NO_INTERNET @"Please check your internet connection and try again.\nIf you receive this message again, please contact support."

#define DEVICE_TYPE_NAME_WEIGHT         @"AnyDeviceWeight"
#define DEVICE_TYPE_NAME_BLOOD_PRESSURE @"AnyDeviceBloodPressure"
#define DEVICE_TYPE_NAME_BLOOD_SUGAR    @"AnyDeviceBloodSugar"
#define DEVICE_TYPE_NAME_BLOOD_OXYGEN   @"AnyDeviceBloodOxygen"
#define DEVICE_TYPE_NAME_TEMPERATURE    @"AnyDeviceTemperature"
#define DEVICE_TYPE_NAME_PEAK_FLOW      @"AnyDevicePeakFlow"

// WCJ new for manual UOM
#define UOM_DISPLAY_KILO                @"Kg"
#define UOM_DISPLAY_DEGC                @"°C"
#define UOM_DISPLAY_MMOLL               @"mmol/L"
#define UOM_USERDEFAULT_KEY_WEIGHT      @"key_weight_default_uom"
#define UOM_USERDEFAULT_KEY_GLUCOSE     @"key_glucose_default_uom"
#define UOM_USERDEFAULT_KEY_TEMP        @"key_temperature_default_uom"
#define UOM_DEFAULT_UOM                 0

#define UOM_DISPLAY_LBS                 @"Lbs"
#define UOM_DISPLAY_MMHG                @"mmHg"
#define UOM_DISPLAY_BPM                 @"BPM"
#define UOM_DISPLAY_MGDL                @"mg/dL"
#define UOM_DISPLAY_PCT                 @"%"
#define UOM_DISPLAY_LMIN                @"L/min"
#define UOM_DISPLAY_FEV                 @"L"
#define UOM_DISPLAY_FVC                 @"L"
#define UOM_DISPLAY_FEV1_FCC_Ratio      @"%"
#define UOM_DISPLAY_DEGF                @"°F"
#define UOM_DISPLAY_WALK_STEPS          @"steps/day"
#define UOM_DISPLAY_RUN_STEPS           @"steps/day"

#define UOM_LBS                         @"Lbs"
#define UOM_MMHG                        @"mmHg"
#define UOM_BPM                         @"BpM"
#define UOM_MGDL                        @"mgdl"
#define UOM_PCT                         @"Percent"
#define UOM_LMIN                        @"L_min"
#define UOM_FEV                         @"L"
#define UOM_FVC                         @"L"
#define UOM_FEV1_FCC_Ratio              @"Percent"
#define UOM_DEGF                        @"F"
#define UOM_WALK_STEPS                  @"steps_day"
#define UOM_RUN_STEPS                   @"steps_day"

#define LABEL_NO_READING                @"--"

#define UPLOAD_PENDING                  @"UploadPending"

// Valid value ranges for measurements
#define MIN_LBS                         0.0
#define MAX_LBS                         600.0
#define MAX_LEN_LBS                     3
//#define NUM_DECIMAL_LBS                 1
#define MAX_DECIMAL_PLACES_LBS          1
#define MAX_DECIMAL_PLACES_KGS          2

#define MIN_MMHG                        0.0
#define MAX_MMHG                        300.0
#define MAX_LEN_MMHG                    3
#define NUM_DECIMAL_MMHG                0

#define MIN_BPM                         20.0
//#define Manual_NR_MIN_BPM               -9999.9899999999998

#define MAX_BPM                         300.0
#define MAX_LEN_BPM                     3
#define NUM_DECIMAL_BPM                 0

#define MIN_MGDL                        20.0
#define MAX_MGDL                        600.0
#define MAX_LEN_MGDL                    3
//#define NUM_DECIMAL_MGDL                0
#define MAX_DECIMAL_PLACES_MGDL         0
#define MAX_DECIMAL_PLACES_MMOL         1

#define MIN_SPO2                        20.0
#define MAX_SPO2                        100.0
#define MAX_LEN_SPO2                    3
#define NUM_DECIMAL_SPO2                1

#define MIN_TEMP_F                      90.0
#define MAX_TEMP_F                      110.0
#define MAX_LEN_TEMP_F                  3
//#define NUM_DECIMAL_TEMP_F              2
#define MAX_DECIMAL_PLACES_DEGF         1
#define MAX_DECIMAL_PLACES_DEGC         1

#define MIN_LMIN_PEF                    20.0
#define MAX_LMIN_PEF                    900.0
#define MAX_LEN_PEF                     3
#define NUM_DECIMAL_PEF                 0

#define MIN_LMIN_FEV1                   0.0
#define MAX_LMIN_FEV1                   20.0
#define MAX_LEN_FEV1                    2
#define NUM_DECIMAL_FEV1                2

#define MIN_FVC                         0.0
#define MAX_FVC                         999.0
#define MAX_LEN_FVC                     3
#define NUM_DECIMAL_FVC                 0

#define MIN_FEV1_FVC_RATIO              0.0
#define MAX_FEV1_FVC_RATIO              101.0
#define MAX_LEN_FEV1_FVC_RATIO          3
#define NUM_DECIMAL_FEV1_FVC_RATIO      2

#define MIN_WALK_STEPS                  0
#define MAX_WALK_STEPS                  100000
#define MAX_LEN_WALK_STEPS              6
#define NUM_DECIMAL_WALK_STEPS          0

#define MIN_RUN_STEPS                  0
#define MAX_RUN_STEPS                  100000
#define MAX_LEN_RUN_STEPS              6
#define NUM_DECIMAL_RUN_STEPS          0


#define EMPTY_GUID                      @"00000000-0000-0000-0000-000000000000"

#define TABLE_HEADER_COLOR [UIColor colorWithRed:((float)((0x3B86C4 & 0xFF0000) >> 16))/255.0 green:((float)((0x3B86C4 & 0xFF00) >> 8))/255.0 blue:((float)(0x3B86C4 & 0xFF))/255.0 alpha:1.0]

#define HS_CONTENT_RECT             CGRectMake(0, 109, 1024, 639)

#define QUESTION_FONT_SIZE          38
#define QUESTION_TEXT_COLOR         [UIColor colorWithRed:0.33 green:0.33 blue:0.33 alpha:1]
#define BUTTON_TEXT_COLOR           [UIColor colorWithRed:1 green:1 blue:1 alpha:0.5]

#define HS_MEDIA_QUESTION_RECT      CGRectMake(50, 0, 924, 150)
#define HS_MEDIA_PREVIEW_RECT       CGRectMake(312, 170, 400, 300)
#define HS_MEDIA_BTN_NEXT_RECT      CGRectMake(544, 500, 220, 115)
#define HS_MEDIA_BTN_VIEW_RECT      CGRectMake(264, 500, 220, 115)

#define DEFAULT_DATA_EXPIRED_DAYS 30

typedef enum {
    CIMeasurementTypeNone = -1,
    CIMeasurementTypeQuestion = 0,
    CIMeasurementTypeBloodSugar = 3,
    CIMeasurementTypeBloodPressure = 4,
    CIMeasurementTypeWeight = 5,
    CIMeasurementTypeOxygen = 6,
    CIMeasurementTypePeakFlow = 7,
    CIMeasurementTypePedometer = 8,
    CIMeasurementTypeTemperature = 18
}CIMeasurementType;

typedef enum {
    CIMeasurementValueTypeOxygen = 2,
    CIMeasurementValueTypePulse = 3,
    CIMeasurementValueTypeSystolic = 4,
    CIMeasurementValueTypeDiastolic = 5,
    CIMeasurementValueTypeWeight = 6,
    CIMeasurementValueTypeGlucose = 7,
    CIMeasurementValueTypePeakExp = 8,
    CIMeasurementValueTypeForcedExp = 9,
    CIMeasurementValueTypeForcedVitalCap = 10,
    CIMeasurementValueTypeFEV1Ratio = 11,
    CIMeasurementValueTypeWalkingSteps = 12,
    CIMeasurementValueTypeRunningSteps = 13,
    CIMeasurementValueTypeTemperature = 18
} CIMeasurementValueType;

typedef enum {
    CIReminderRecurrenceTypeDaily = 1,
    CIReminderRecurrenceTypeWeekly = 2,
    CIReminderRecurrenceTypeMonthly = 3,
    CIReminderRecurrenceTypeSingle = 4,
    CIReminderRecurrenceTypeTraining = 5
}CIReminderRecurrenceType;

typedef enum {
    CIProtocolStepTypeNone = 0,
    CIProtocolStepTypeQuestion = 1,
    CIProtocolStepTypeAnswer = 2,
    CIProtocolStepTypeHealthTip = 3,
    CIProtocolStepTypeDocument = 4,
    CIProtocolStepTypeVideo = 5,
    CIProtocolStepTypeMeasurement = 6,
    CIProtocolStepTypeThreshold = 7,
}CIProtocolStepType;

typedef enum {
    CIHealthSessionResultTypeNone = 0,
    CIHealthSessionResultTypeAnswerSet = 3,
    CIHealthSessionResultTypeAnswer = 4,
    CIHealthSessionResultTypeStatement = 5,
    CIHealthSessionResultTypeMeasurement = 11,
}CIHealthSessionResultType;

typedef enum {
    CIConnectionTypeNotSet = 0,
    CIConnectionTypeBroadband = 1,
    CIConnectionTypePOTS = 2,
    CIConnectionTypeUnknown = 3,
}CIConnectionType;

typedef enum {
    CISyncStatusTypeIncomplete = 1,
    CISyncStatusTypeComplete = 2,
    CISyncStatusTypePending = 3,
}CISyncStatusType;

typedef enum {
    CIVitalOptionsNone = 0,
    CIVitalOptionsWireless = 1,
    CIVitalOptionsManual = 2,
    CIVitalOptionsBoth = 3,
}CIVitalOptionsType;

typedef enum {
    CIMeasurementAppErrorCodeNone = -1,
    CIMeasurementAppErrorCodeUnknown = 0,
    CIMeasurementAppErrorCodeDeviceNotFound = 1,
    CIMeasurementAppErrorCodeTimeout = 3,
}CIMeasurementAppErrorCodeType;

typedef enum {
    CIDashboardFlagsNone =                  0x00,
    CIDashboardFlagsShowUpcomingSessions =  0x01,
    CIDashboardFlagsShowMeasurements =      0x02,
    CIDashboardFlagsShowLibrary =           0x04,
    CIDashboardFlagsShowSessionStartTime =  0x08,
} CIDashboardFlagsType;

typedef enum {
    CINotificationFlagsNone =               0x00,
    CINotificationFlagsStartReminder =      0x01,
    CINotificationFlagsCompletionReminder = 0x02,
    CINotificationFlagsSilentPeriod =       0x04,
} CINotificationFlagsType;

typedef enum {
    CILoginActionNone,
    CILoginActionShowVideoCallAlert
} CILoginActionType;

// Logging/Debug helper macros with line and function name info

// DLog logs only in DEBUG builds
#ifdef DEBUG
#define DLog(fmt, ...) NSLog((@"%s [Line %d] " fmt), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)
#else
#define DLog(...)
#endif

#ifdef ADHOC
#define ADHOCLog(fmt, ...) NSLog((@"%s [Line %d] " fmt), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)
#else
#define ADHOCLog(...)
#endif

// Log an NSError object
#ifdef DEBUG
#define LogError(error) if (error) {\
NSLog(@"%s [Line %d]: %@\n\t%@", __PRETTY_FUNCTION__, __LINE__, [error localizedFailureReason], [error localizedDescription]);\
}
#else
#   define LogError(error)
#endif


#endif
