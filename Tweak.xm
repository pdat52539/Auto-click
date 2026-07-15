// AutoClicker - simple tap simulator tweak
// Reads settings from /var/mobile/Library/Preferences/com.yourname.autoclicker.plist
// Keys: Enabled (bool), X (float), Y (float), Interval (float, seconds)
// Toggle live via: notifyutil -p com.yourname.autoclicker/reload

#import <UIKit/UIKit.h>
#import <IOKit/hid/IOHIDEventSystemClient.h>
#import <IOKit/hid/IOHIDEvent.h>

static NSString * const kPrefsPath = @"/var/mobile/Library/Preferences/com.yourname.autoclicker.plist";
static NSString * const kReloadNotification = "com.yourname.autoclicker/reload";

static BOOL gEnabled = NO;
static CGFloat gX = 100;
static CGFloat gY = 100;
static NSTimeInterval gInterval = 1.0;
static NSTimer *gTimer = nil;
static IOHIDEventSystemClientRef gHIDClient = NULL;

static void LoadPreferences(void) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    gEnabled = [prefs[@"Enabled"] boolValue];
    gX = prefs[@"X"] ? [prefs[@"X"] floatValue] : 100;
    gY = prefs[@"Y"] ? [prefs[@"Y"] floatValue] : 100;
    gInterval = prefs[@"Interval"] ? [prefs[@"Interval"] doubleValue] : 1.0;
}

// Builds and dispatches a synthetic finger-down + finger-up digitizer event
// at the configured screen point. This relies on private IOHIDEvent APIs.
static void SendTap(CGFloat x, CGFloat y) {
    if (!gHIDClient) return;

    uint64_t timestamp = mach_absolute_time();
    IOHIDDigitizerTransducerType type = kIOHIDDigitizerTransducerTypeFinger;

    IOHIDEventRef down = IOHIDEventCreateDigitizerFingerEvent(
        kCFAllocatorDefault, timestamp, 1, type,
        x, y, 0, 0, 0, 1, 1, 0);
    if (down) {
        IOHIDEventSystemClientDispatchEvent(gHIDClient, down);
        CFRelease(down);
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        uint64_t upTimestamp = mach_absolute_time();
        IOHIDEventRef up = IOHIDEventCreateDigitizerFingerEvent(
            kCFAllocatorDefault, upTimestamp, 1, type,
            x, y, 0, 0, 0, 0, 0, 0);
        if (up) {
            IOHIDEventSystemClientDispatchEvent(gHIDClient, up);
            CFRelease(up);
        }
    });
}

static void StartTimer(void) {
    [gTimer invalidate];
    if (!gEnabled) return;
    gTimer = [NSTimer scheduledTimerWithTimeInterval:gInterval repeats:YES block:^(NSTimer *timer) {
        SendTap(gX, gY);
    }];
}

static void ReloadCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    LoadPreferences();
    StartTimer();
}

%ctor {
    gHIDClient = IOHIDEventSystemClientCreate(kCFAllocatorDefault);
    LoadPreferences();

    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL, ReloadCallback,
        (__bridge CFStringRef)kReloadNotification,
        NULL, CFNotificationSuspensionBehaviorDeliverImmediately);

    dispatch_async(dispatch_get_main_queue(), ^{
        StartTimer();
    });
}
