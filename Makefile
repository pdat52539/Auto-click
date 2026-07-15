TARGET := iphone:clang:latest:12.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AutoClicker
AutoClicker_FILES = Tweak.xm
AutoClicker_CFLAGS = -fobjc-arc
AutoClicker_FRAMEWORKS = UIKit CoreGraphics
AutoClicker_PRIVATE_FRAMEWORKS = IOKit

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 SpringBoard"
