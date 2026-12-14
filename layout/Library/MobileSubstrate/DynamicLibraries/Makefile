TARGET := iphone:clang:latest:14.0
ARCHS := arm64 arm64e
INSTALL_TARGET_PROCESSES = FreeFire

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FreeFireMenu

FreeFireMenu_FILES = Tweak.xm Menu.m Patcher.m
FreeFireMenu_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics
FreeFireMenu_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-const-variable -Wno-unused-variable

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 FreeFire || true"
