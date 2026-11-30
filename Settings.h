#import <Foundation/Foundation.h>
#import <notify.h>
#define FIVE_GHZ_DOMAIN CFSTR("local.fiveghz")
#define ROAM "local.fiveghz.request-roam"
static inline BOOL enabled(void) {
    CFPropertyListRef value = CFPreferencesCopyValue(CFSTR("BandControlEnabled"), FIVE_GHZ_DOMAIN,
                                                      CFSTR("mobile"), kCFPreferencesAnyHost);
    return [CFBridgingRelease(value) isEqual:@YES];
}

