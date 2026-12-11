ARCHS = arm64
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = 34306jit

# ВАЖНО: компилируем только нужные .cpp файлы, без imgui_widgets.cpp
34306jit_FILES = $(wildcard *.mm) $(wildcard *.m) imgui.cpp imgui_draw.cpp imgui_tables.cpp

34306jit_CFLAGS = -fobjc-arc -Wno-everything -Wno-error -I.
34306jit_CCFLAGS = -std=c++11 -Wno-everything -Wno-error -I.

34306jit_LDFLAGS = -framework UIKit -framework Foundation -framework Metal -framework MetalKit -framework CoreGraphics -L. -ldobby

include $(THEOS_MAKE_PATH)/tweak.mk
