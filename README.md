# FiveGHz

An independent rootless tweak for iPhone XS on iOS 15. Install PreferenceLoader and the .deb with Sileo, then restart userspace from your jailbreak app once to start the separate monitor and reload wifid. Go to Settings → FiveGHz → Use 5 GHz only. The switch defaults to off and applies live.

FiveGHz checks the current channel about every two seconds while enabled. When it detects 2.4 GHz it asks the Wi-Fi service to roam to 5 GHz on the current network. If it still observes 2.4 GHz eight seconds later, it releases the association. iOS can auto-join again. This permits brief 2.4 GHz traffic, and on a 2.4 GHz-only network Wi-Fi can cycle and data may use cellular. The switch controls future requests. After switching it off, rejoin normally if Wi-Fi was already disconnected.

Build with Theos and a current arm64e-capable Apple toolchain using `make package FINALPACKAGE=1`. The Makefile targets rootless iOS 15. The injection filter includes only wifid. SpringBoard does not load FiveGHz. Version 0.2 uses a fresh preference key so monitoring starts disabled after upgrading. Private interfaces require device verification. On a dual-band router check the band in the router's connected-client list. On a 2.4 GHz-only access point verify disconnect with the switch on and stable connectivity when off.

The private roam notification and its field names are documented in the [band-switcher research](https://github.com/scog3/iOS-WiFi-tether/blob/main/src/roam/roam.m).

Version 0.3 schedules MobileWiFi on the main run loop and reads channel flags if the channel number is missing. Reopen Settings → FiveGHz to read the monitor status, last check and disconnect request count. The count measures calls, not confirmed disconnects.
