ARCHS = arm64
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = 34306jit
34306jit_FILES = $(wildcard *.mm) $(wildcard *.m) $(wildcard *.cpp)

# -fpermissive говорит компилятору игнорировать ошибки строгой типизации
34306jit_CFLAGS = -fobjc-arc -Wno-everything -Wno-error -fpermissive -I.
34306jit_CCFLAGS = -std=c++11 -Wno-everything -Wno-error -fpermissive -I.
34306jit_LDFLAGS = -framework UIKit -framework Foundation -framework Metal -framework MetalKit -framework CoreGraphics -L. -ldobby

include $(THEOS_MAKE_PATH)/tweak.mk
