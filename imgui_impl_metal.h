// dear imgui: Renderer Backend for Metal
// This needs to be used along with a Platform Backend (e.g. OSX)

#pragma once
#include "imgui.h"      // IMGUI_IMPL_API

struct ImDrawData;
@protocol MTLDevice;
@protocol MTLCommandBuffer;
@protocol MTLCommandEncoder;
@protocol MTLTexture;
@class MTLRenderPassDescriptor;

IMGUI_IMPL_API bool     ImGui_ImplMetal_Init(id<MTLDevice> device);
IMGUI_IMPL_API void     ImGui_ImplMetal_Shutdown();
IMGUI_IMPL_API void     ImGui_ImplMetal_NewFrame(MTLRenderPassDescriptor* renderPassDescriptor);
IMGUI_IMPL_API void     ImGui_ImplMetal_RenderDrawData(ImDrawData* draw_data,
                                                       id<MTLCommandBuffer> commandBuffer,
                                                       id<MTLRenderCommandEncoder> commandEncoder);
