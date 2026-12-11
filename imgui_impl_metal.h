#pragma once
#include "imgui.h"
#import <Metal/Metal.h>

IMGUI_IMPL_API bool     ImGui_ImplMetal_Init(id<MTLDevice> device);
IMGUI_IMPL_API void     ImGui_ImplMetal_Shutdown();
IMGUI_IMPL_API void     ImGui_ImplMetal_NewFrame(MTLRenderPassDescriptor* renderPassDescriptor);
IMGUI_IMPL_API void     ImGui_ImplMetal_RenderDrawData(ImDrawData* draw_data,
                                                       id<MTLCommandBuffer> commandBuffer,
                                                       id<MTLRenderCommandEncoder> commandEncoder);
