TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := FABLE
FABLE_FILES := FABLE/FABLE.xm FABLE/FABLEPreferences.m FABLE/FABLEGlassSurface.m FABLE/FABLEDIslandController.m FABLE/FABLECustomizerController.m FABLE/FABLELockStudioController.m FABLE/FABLEControlCentreController.m FABLE/FABLEKeyStore.m FABLE/FABLEIntelligenceController.m FABLE/FABLEUIEffects.xm FABLE/FABLEHomeStudioController.m FABLE/FABLELockPullSheetController.m
FABLE_CFLAGS := -fobjc-arc -Wall
FABLE_FRAMEWORKS := UIKit QuartzCore Security MediaPlayer AVFoundation

include $(THEOS_MAKE_PATH)/tweak.mk
