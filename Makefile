THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64e
TARGET = iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk
TWEAK_NAME = FiveGHz
FiveGHz_FILES = FiveGHz.m
FiveGHz_CFLAGS = -fobjc-arc
FiveGHz_FRAMEWORKS = Foundation CoreFoundation
TOOL_NAME = fiveghz-monitor
fiveghz-monitor_ARCHS = arm64
fiveghz-monitor_FILES = Monitor.m
fiveghz-monitor_FRAMEWORKS = Foundation CoreFoundation
fiveghz-monitor_PRIVATE_FRAMEWORKS = MobileWiFi
fiveghz-monitor_CFLAGS = -fobjc-arc
fiveghz-monitor_CODESIGN_FLAGS = -SMonitor.entitlements
fiveghz-monitor_INSTALL_PATH = /usr/libexec
include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/tool.mk
