#import "Settings.h"
@protocol FiveGHzRoamManager
+ (id)sharedWiFiRoamManager;
- (dispatch_queue_t)dispatchQueue;
@end

static void postRoam(void *unused) {
    if (!enabled()) return;
    // Private local notification used by the iOS 15 Wi-Fi roam manager.
    // The "manger" spelling is part of the interface.
    NSDictionary *info = @{@"com.apple.wifid.wifiroammangerroamtype": @((char)2),
                           @"com.apple.wifid.wifiroammangerroamreason": @5};
    CFNotificationCenterPostNotification(CFNotificationCenterGetLocalCenter(),
        CFSTR("com.apple.wifid.wifiroammanagerroamnotification"), NULL,
        (__bridge CFDictionaryRef)info, true);
}

static void requestRoam(CFNotificationCenterRef center, void *observer, CFStringRef name,
                        const void *object, CFDictionaryRef userInfo) {
    // Darwin notifications are public. Coalesce requests before accessing preferences.
    static NSTimeInterval nextRequest;
    NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;
    if (now < nextRequest) return;
    nextRequest = now + 8;
    CFPreferencesSynchronize(FIVE_GHZ_DOMAIN, CFSTR("mobile"), kCFPreferencesAnyHost);
    if (!enabled()) return;
    Class<FiveGHzRoamManager> cls = (Class)NSClassFromString(@"WiFiRoamManager");
    if (![(id)cls respondsToSelector:@selector(sharedWiFiRoamManager)]) return;
    id<FiveGHzRoamManager> roam = [cls sharedWiFiRoamManager];
    if (![(id)roam respondsToSelector:@selector(dispatchQueue)]) return;
    dispatch_queue_t queue = [roam dispatchQueue];
    if (!queue) return;
    dispatch_async_f(queue, NULL, postRoam);
}

__attribute__((constructor)) static void observeRequests(void) {
    static char observer;
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), &observer,
        requestRoam, CFSTR(ROAM), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
}
