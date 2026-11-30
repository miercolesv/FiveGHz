#import "Settings.h"
#import "Band.h"

extern CFTypeRef WiFiManagerClientCreate(CFAllocatorRef, int);
extern void WiFiManagerClientScheduleWithRunLoop(CFTypeRef, CFRunLoopRef, CFStringRef);
extern void WiFiManagerClientUnscheduleFromRunLoop(CFTypeRef, CFRunLoopRef, CFStringRef);
extern CFArrayRef WiFiManagerClientCopyDevices(CFTypeRef);
extern CFTypeRef WiFiDeviceClientCopyCurrentNetwork(CFTypeRef);
extern CFTypeRef WiFiNetworkGetProperty(CFTypeRef, CFStringRef);
extern void WiFiDeviceClientDisassociate(CFTypeRef);

static CFTypeRef manager;
static NSTimeInterval deadline;
static NSUInteger requests;
static NSDateFormatter *clockFormat;
static NSString *lastStatus;
static NSTimeInterval lastWrite;

static void report(NSString *message) {
    NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;
    if ([message isEqual:lastStatus] && now - lastWrite < 30) return;
    lastStatus = [message copy];
    lastWrite = now;
    CFPreferencesSetAppValue(CFSTR("MonitorState"), (__bridge CFStringRef)message, FIVE_GHZ_DOMAIN);
    NSString *time = [clockFormat stringFromDate:NSDate.date];
    CFPreferencesSetAppValue(CFSTR("CheckedAt"), (__bridge CFStringRef)time, FIVE_GHZ_DOMAIN);
    CFPreferencesSetAppValue(CFSTR("DisconnectCount"), (__bridge CFStringRef)@(requests).stringValue, FIVE_GHZ_DOMAIN);
    CFPreferencesAppSynchronize(FIVE_GHZ_DOMAIN);
}

static NSInteger propertyNumber(CFTypeRef radio, CFStringRef key) {
    id value = (__bridge id)WiFiNetworkGetProperty(radio, key);
    return [value respondsToSelector:@selector(integerValue)] ? [value integerValue] : 0;
}

static void check(void) {
    // Refresh even if the switch notification was missed.
    CFPreferencesAppSynchronize(FIVE_GHZ_DOMAIN);
    if (!CFPreferencesGetAppBooleanValue(CFSTR("BandControlEnabled"), FIVE_GHZ_DOMAIN, NULL)) {
        deadline = 0;
        if (manager) {
            WiFiManagerClientUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
            CFRelease(manager);
            manager = NULL;
        }
        report(@"Switch off");
        return;
    }

    if (!manager) {
        manager = WiFiManagerClientCreate(NULL, 0);
        if (!manager) {
            report(@"Wi-Fi service unavailable");
            return;
        }
        WiFiManagerClientScheduleWithRunLoop(manager, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
    }

    NSArray *devices = CFBridgingRelease(WiFiManagerClientCopyDevices(manager));
    for (id device in devices) {
        CFTypeRef radio = WiFiDeviceClientCopyCurrentNetwork((__bridge CFTypeRef)device);
        if (!radio) continue;
        NSInteger channel = propertyNumber(radio, CFSTR("CHANNEL"));
        enum Band band = bandForXS(channel, propertyNumber(radio, CFSTR("CHANNEL_FLAGS")));
        CFRelease(radio);
        if (band != Band24) {
            deadline = 0;
            report(band == Band5 ? @"On 5 GHz" : @"Channel unavailable");
            return;
        }

        NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;
        if (!deadline) {
            deadline = now + 8;
            notify_post(ROAM);
        } else if (now >= deadline) {
            requests++;
            report(@"Disconnect requested");
            WiFiDeviceClientDisassociate((__bridge CFTypeRef)device);
            deadline = 0;
            return;
        }
        report(@"On 2.4 GHz");
        return;
    }
    deadline = 0;
    report(devices.count ? @"No current network" : @"No Wi-Fi interface");
}

int main(void) {
    @autoreleasepool {
        clockFormat = [NSDateFormatter new];
        clockFormat.dateFormat = @"HH:mm:ss";
        int token;
        notify_register_dispatch("local.fiveghz.settings", &token, dispatch_get_main_queue(),
                                 ^(int unused) { check(); });
        [NSTimer scheduledTimerWithTimeInterval:2 repeats:YES block:^(NSTimer *unused) { check(); }];
        check();
        [[NSRunLoop mainRunLoop] run];
    }
    return 0;
}
