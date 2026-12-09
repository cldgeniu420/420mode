ARCHS = arm64
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = Spotify

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Mode420

Mode420_FILES = Tweak.x
Mode420_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
Mode420_FRAMEWORKS = UIKit QuartzCore Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
