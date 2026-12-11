ARCHS = arm64
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = 34306jit

# Мы берем все файлы .mm и .m, но из .cpp оставляем только базовые (без тяжелых виджетов)
34306jit_FILES = $(wildcard *.mm) $(wildcard *.m) imgui.cpp imgui_tables.cpp

# Флаги компилятора: подавляем предупреждения, ищем файлы в текущей папке
34306jit_CFLAGS = -fobjc-arc -Wno-everything -Wno-error -I.
34306jit_CCFLAGS = -std=c++11 -Wno-everything -Wno-error -I.

# Подключаем фреймворки и библиотеку Dobby
34306jit_LDFLAGS = -framework UIKit -framework Foundation -framework Metal -framework MetalKit -framework CoreGraphics -L. -ldobby

include $(THEOS_MAKE_PATH)/tweak.mk
