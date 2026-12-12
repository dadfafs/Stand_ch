ARCHS = arm64
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = 333

# Файлы проекта
333_FILES = Tweak.xm Menu.mm imgui.cpp imgui_draw.cpp imgui_tables.cpp imgui_widgets.cpp imgui_impl_metal.mm

# === КЛЮЧЕВОЙ ФЛАГ: ОТКЛЮЧАЕМ SUBSTRATE ===
# Заставляем Theos использовать внутренний генератор хуков и не линковать CydiaSubstrate
333_USE_SUBSTRATE = 0

# Подключаем Dobby (убедись, что libdobby.a и dobby.h лежат в корне репозитория)
333_OBJ_FILES = libdobby.a

# Флаги компиляции
333_CFLAGS = -fobjc-arc -I. -Wno-everything
333_CCFLAGS = -std=c++11 -I. -Wno-everything
333_LDFLAGS = -framework UIKit -framework Foundation -framework CoreGraphics -framework Metal -framework MetalKit

include $(THEOS_MAKE_PATH)/tweak.mk
