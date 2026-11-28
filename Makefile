TARGET := iphone:clang:18.1:14.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_LAYOUT_DIR_NAME = scripts/layout

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SmartisanReplay

SmartisanReplay_FILES = $(sort $(shell find Sources Shared -name '*.swift' -o -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp'))
SmartisanReplay_BUNDLE_RESOURCE_DIRS = .build/resources
ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
SmartisanReplay_LIBRARIES += roothide
endif
SmartisanReplay_SWIFTFLAGS = -ISources/Bridge/include
SmartisanReplay_CFLAGS = -fobjc-arc -ISources/Bridge/include

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += Preferences
include $(THEOS_MAKE_PATH)/aggregate.mk

after-stage::
	mkdir -p "$(THEOS_STAGING_DIR)/Library/Themes"
	cp -R .build/themes/. "$(THEOS_STAGING_DIR)/Library/Themes/"

before-package::
	sed -i '' 's/$${MINIMUM_IOS}/$(_THEOS_TARGET_OS_DEPLOYMENT_VERSION)/g' "$(THEOS_STAGING_DIR)/DEBIAN/control"
