TARGET := iphone:clang:18.1:14.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = SmartisanReplayPreferences

SmartisanReplayPreferences_FILES = Sources/RootListController.swift ../Shared/Configuration/PreferenceDomain.swift
SmartisanReplayPreferences_INSTALL_PATH = /Library/PreferenceBundles
ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
SmartisanReplayPreferences_LIBRARIES += roothide
endif

# Only the Preferences linker stub is added; public frameworks come from Xcode.
SmartisanReplayPreferences_LDFLAGS = -F$(THEOS_PROJECT_DIR)/.build/private-frameworks

include $(THEOS_MAKE_PATH)/bundle.mk
