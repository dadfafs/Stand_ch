#import "imgui.h"
#import "imgui_impl_metal.h"
#import <Metal/Metal.h>

struct ImGui_ImplMetal_Data
{
    id<MTLDevice>               Device;
    id<MTLCommandQueue>         CommandQueue;
    id<MTLRenderPipelineState>  PipelineState;
    id<MTLBuffer>               VertexBuffer;
    id<MTLTexture>              FontTexture;
    id<MTLSamplerState>         FontSampler;
};

static ImGui_ImplMetal_Data* ImGui_ImplMetal_GetBackendData()
{
    return ImGui::GetCurrentContext() ? (ImGui_ImplMetal_Data*)ImGui::GetIO().BackendRendererUserData : NULL;
}

static void ImGui_ImplMetal_CreateFontsTexture(id<MTLDevice> device)
{
    ImGui_ImplMetal_Data* bd = ImGui_ImplMetal_GetBackendData();
    ImGuiIO& io = ImGui::GetIO();
    unsigned char* pixels;
    int width, height;
    io.Fonts->GetTexDataAsRGBA32(&pixels, &width, &height);

    MTLTextureDescriptor* texture_desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:(NSUInteger)width height:(NSUInteger)height mipmapped:NO];
    texture_desc.usage = MTLTextureUsageShaderRead;
    texture_desc.storageMode = MTLStorageModeShared;
    bd->FontTexture = [device newTextureWithDescriptor:texture_desc];
    [bd->FontTexture replaceRegion:MTLRegionMake2D(0, 0, (NSUInteger)width, (NSUInteger)height) mipmapLevel:0 withBytes:pixels bytesPerRow:(NSUInteger)width * 4];
    io.Fonts->SetTexID((ImTextureID)(intptr_t)bd->FontTexture);

    MTLSamplerDescriptor* sampler_desc = [[MTLSamplerDescriptor alloc] init];
    sampler_desc.minFilter = MTLSamplerMinMagFilterLinear;
    sampler_desc.magFilter = MTLSamplerMinMagFilterLinear;
    sampler_desc.mipFilter = MTLSamplerMipFilterNotMipmapped;
    sampler_desc.sAddressMode = MTLSamplerAddressModeClampToEdge;
    sampler_desc.tAddressMode = MTLSamplerAddressModeClampToEdge;
    bd->FontSampler = [device newSamplerStateWithDescriptor:sampler_desc];
}

bool ImGui_ImplMetal_Init(id<MTLDevice> device)
{
    ImGuiIO& io = ImGui::GetIO();
    ImGui_ImplMetal_Data* bd = IM_NEW(ImGui_ImplMetal_Data)();
    io.BackendRendererUserData = (void*)bd;
    io.BackendRendererName = "imgui_impl_metal";
    io.BackendFlags |= ImGuiBackendFlags_RendererHasVtxOffset;
    bd->Device = device;
    bd->CommandQueue = [device newCommandQueue];
    ImGui_ImplMetal_CreateFontsTexture(device);
    return true;
}

void ImGui_ImplMetal_Shutdown()
{
    ImGui_ImplMetal_Data* bd = ImGui_ImplMetal_GetBackendData();
    IM_ASSERT(bd != NULL && "No renderer backend to shutdown, or already shutdown?");
    bd->FontTexture = nil;
    bd->FontSampler = nil;
    bd->CommandQueue = nil;
    bd->Device = nil;
    ImGuiIO& io = ImGui::GetIO();
    io.BackendRendererName = NULL;
    io.BackendRendererUserData = NULL;
    IM_DELETE(bd);
}

void ImGui_ImplMetal_NewFrame(MTLRenderPassDescriptor* renderPassDescriptor)
{
    ImGui_ImplMetal_Data* bd = ImGui_ImplMetal_GetBackendData();
    IM_ASSERT(bd != NULL && "Did you call ImGui_ImplMetal_Init()?");
}

void ImGui_ImplMetal_RenderDrawData(ImDrawData* draw_data, id<MTLCommandBuffer> commandBuffer, id<MTLRenderCommandEncoder> commandEncoder)
{
    int fb_width = (int)(draw_data->DisplaySize.x * draw_data->FramebufferScale.x);
    int fb_height = (int)(draw_data->DisplaySize.y * draw_data->FramebufferScale.y);
    if (fb_width <= 0 || fb_height <= 0) return;

    ImGui_ImplMetal_Data* bd = ImGui_ImplMetal_GetBackendData();
    if (bd->PipelineState == nil) {
        NSString *shaderSource = @R"(#include <metal_stdlib>
                                          using namespace metal;
                                          struct ImDrawVert { packed_float2 pos; packed_float2 uv; packed_uint col; };
                                          struct VOut { float4 pos [[position]]; float2 uv; float4 col; };
                                          vertex VOut vs_main(device const ImDrawVert *vdata [[buffer(0)]], constant float4x4 &proj [[buffer(1)]], uint vid [[vertex_id]]) {
                                              VOut out;
                                              out.pos = proj * float4(vdata[vid].pos, 0, 1);
                                              out.uv = vdata[vid].uv;
                                              uint col = vdata[vid].col;
                                              out.col = float4(col & 0xFF, (col >> 8) & 0xFF, (col >> 16) & 0xFF, (col >> 24) & 0xFF) / 255.0;
                                              out.col = float4(out.col.z, out.col.y, out.col.x, out.col.w);
                                              return out;
                                          }
                                          fragment float4 fs_main(VOut in [[stage_in]], texture2d<float> tex [[texture(0)]], sampler texSmpl [[sampler(0)]]) {
                                              return in.col * tex.sample(texSmpl, in.uv);
                                          })";
        NSError* error = nil;
        id<MTLLibrary> library = [bd->Device newLibraryWithSource:shaderSource options:nil error:&error];
        if (!library) return;
        id<MTLFunction> vertexFunction = [library newFunctionWithName:@"vs_main"];
        id<MTLFunction> fragmentFunction = [library newFunctionWithName:@"fs_main"];

        MTLRenderPipelineDescriptor* pipeline_desc = [[MTLRenderPipelineDescriptor alloc] init];
        pipeline_desc.vertexFunction = vertexFunction;
        pipeline_desc.fragmentFunction = fragmentFunction;
        pipeline_desc.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;
        pipeline_desc.colorAttachments[0].blendingEnabled = YES;
        pipeline_desc.colorAttachments[0].rgbBlendOperation = MTLBlendOperationAdd;
        pipeline_desc.colorAttachments[0].alphaBlendOperation = MTLBlendOperationAdd;
        pipeline_desc.colorAttachments[0].sourceRGBBlendFactor = MTLBlendFactorSourceAlpha;
        pipeline_desc.colorAttachments[0].sourceAlphaBlendFactor = MTLBlendFactorSourceAlpha;
        pipeline_desc.colorAttachments[0].destinationRGBBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
        pipeline_desc.colorAttachments[0].destinationAlphaBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
        bd->PipelineState = [bd->Device newRenderPipelineStateWithDescriptor:pipeline_desc error:&error];
    }
    
    ImVec2 clip_off = draw_data->DisplayPos;
    ImVec2 clip_scale = draw_data->FramebufferScale;
    
    [commandEncoder setRenderPipelineState:bd->PipelineState];
    [commandEncoder setVertexBytes:(void*)&draw_data->DisplaySize length:sizeof(draw_data->DisplaySize) atIndex:1];

    for (int n = 0; n < draw_data->CmdListsCount; n++)
    {
        const ImDrawList* cmd_list = draw_data->CmdLists[n];
        id<MTLBuffer> vtx_buffer = [bd->Device newBufferWithBytes:(const void*)cmd_list->VtxBuffer.Data length:cmd_list->VtxBuffer.Size * sizeof(ImDrawVert) options:MTLResourceStorageModeShared];
        id<MTLBuffer> idx_buffer = [bd->Device newBufferWithBytes:(const void*)cmd_list->IdxBuffer.Data length:cmd_list->IdxBuffer.Size * sizeof(ImDrawIdx) options:MTLResourceStorageModeShared];

        for (int cmd_i = 0; cmd_i < cmd_list->CmdBuffer.Size; cmd_i++)
        {
            const ImDrawCmd* pcmd = &cmd_list->CmdBuffer[cmd_i];
            if (pcmd->UserCallback != NULL) { pcmd->UserCallback(cmd_list, pcmd); }
            else {
                ImVec4 clip_rect;
                clip_rect.x = (pcmd->ClipRect.x - clip_off.x) * clip_scale.x;
                clip_rect.y = (pcmd->ClipRect.y - clip_off.y) * clip_scale.y;
                clip_rect.z = (pcmd->ClipRect.z - clip_off.x) * clip_scale.x;
                clip_rect.w = (pcmd->ClipRect.w - clip_off.y) * clip_scale.y;

                if (clip_rect.x < fb_width && clip_rect.y < fb_height && clip_rect.z >= 0.0f && clip_rect.w >= 0.0f)
                {
                    MTLScissorRect scissor_rect;
                    scissor_rect.x = MAX((int)clip_rect.x, 0);
                    scissor_rect.y = MAX((int)clip_rect.y, 0);
                    scissor_rect.width = MIN((int)(clip_rect.z - clip_rect.x), fb_width - scissor_rect.x);
                    scissor_rect.height = MIN((int)(clip_rect.w - clip_rect.y), fb_height - scissor_rect.y);
                    [commandEncoder setScissorRect:scissor_rect];
                    id<MTLTexture> tex = (__bridge id<MTLTexture>)(void *)(pcmd->TextureId)
                    [commandEncoder setFragmentTexture:tex atIndex:0];
                    [commandEncoder setFragmentTexture:(__bridge id<MTLTexture>)(intptr_t)pcmd->TextureId atIndex:0];
                    [commandEncoder setFragmentTexture:(__bridge id<MTLTexture>)(void*)(intptr_t)pcmd->TextureId atIndex:0];
                    [commandEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:pcmd->ElemCount indexType:sizeof(ImDrawIdx) == 2 ? MTLIndexTypeUInt16 : MTLIndexTypeUInt32 indexBuffer:idx_buffer indexBufferOffset:pcmd->IdxOffset * sizeof(ImDrawIdx)];
                }
            }
        }
    }
}
