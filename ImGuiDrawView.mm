#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import <mach-o/dyld.h>
#import <string>
#import <mach/mach.h>
#import <libkern/OSByteOrder.h>

#import "CaptainHook.h"
#import "ImGuiDrawView.h"
#import "imgui.h"
#import "imgui_impl_metal.h"
#import "zzz.h"
#import "il2cpp.h"

@interface ImGuiDrawView () <MTKViewDelegate>
@property (nonatomic, strong) id <MTLDevice> device;
@property (nonatomic, strong) id <MTLCommandQueue> commandQueue;
@end

@implementation ImGuiDrawView

static bool show_wh = false;
static bool show_aim = false;
static bool MenDeal = false;

// --- БЕЗОПАСНЫЙ ПАТЧ АНТИЧИТА ---
uintptr_t get_unity_address(uint64_t offset) {
    const char *fileName = "UnityFramework";
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, fileName)) {
            return _dyld_get_image_vmaddr_slide(i) + offset;
        }
    }
    return 0;
}

void patch_anticheat() {
    Il2CppAttach();
    Il2CppMethod& getClass(const char* namespaze, const char* className);
    uint64_t getMethod(const char* methodName, int argsCount);
    Il2CppMethod methodAccess("Project.Plugins_d.dll");

    // Патчим IsSystemDylib, чтобы он всегда возвращал true (не палил наш dylib)
    uint64_t offset = methodAccess.getClass("Axlebolt.Standoff.Anitcheat", "SRIosAc").getMethod("IsSystemDylib", 1);
    uintptr_t address = get_unity_address(offset);
    
    if (address) {
        mach_port_t port = mach_task_self();
        vm_protect(port, (mach_vm_address_t)address, 8, false, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
        // mov w0, #1 (возврат true) ; ret (выход)
        uint32_t code[2] = {0x52800020, 0xD65F03C0};
        vm_write(port, (mach_vm_address_t)address, (vm_offset_t)code, 8);
        vm_protect(port, (mach_vm_address_t)address, 8, false, VM_PROT_READ | VM_PROT_EXECUTE);
    }
}

- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    _device = MTLCreateSystemDefaultDevice();
    _commandQueue = [_device newCommandQueue];
    if (!self.device) abort();

    IMGUI_CHECKVERSION();
    ImGui::CreateContext();
    ImGuiIO& io = ImGui::GetIO(); (void)io;
    ImGui::StyleColorsClassic();
    io.Fonts->AddFontFromMemoryCompressedTTF((void*)zzz_compressed_data, zzz_compressed_size, 60.0f, NULL, io.Fonts->GetGlyphRangesVietnamese());
    ImGui_ImplMetal_Init(_device);

    // Запускаем патч, когда меню первый раз инициализируется (игра уже точно загружена)
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        patch_anticheat();
    });
    return self;
}

+ (void)showChange:(BOOL)open { MenDeal = open; }
- (MTKView *)mtkView { return (MTKView *)self.view; }

- (void)loadView {
    self.view = [[MTKView alloc] initWithFrame:[UIScreen mainScreen].bounds];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.mtkView.device = self.device;
    self.mtkView.delegate = self;
    self.mtkView.clearColor = MTLClearColorMake(0, 0, 0, 0);
    self.mtkView.backgroundColor = [UIColor clearColor];
}

- (void)updateIOWithTouchEvent:(UIEvent *)event {
    UITouch *anyTouch = event.allTouches.anyObject;
    CGPoint loc = [anyTouch locationInView:self.view];
    ImGuiIO &io = ImGui::GetIO();
    io.MousePos = ImVec2(loc.x, loc.y);
    io.MouseDown[0] = (anyTouch.phase != UITouchPhaseEnded && anyTouch.phase != UITouchPhaseCancelled);
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }

- (void)drawInMTKView:(MTKView*)view {
    ImGuiIO& io = ImGui::GetIO();
    io.DisplaySize = ImVec2(view.bounds.size.width, view.bounds.size.height);
    io.DisplayFramebufferScale = ImVec2(UIScreen.mainScreen.scale, UIScreen.mainScreen.scale);
    io.DeltaTime = 1 / 60.0f;
    
    id<MTLCommandBuffer> commandBuffer = [self.commandQueue commandBuffer];
    MTLRenderPassDescriptor* desc = view.currentRenderPassDescriptor;
    if (desc != nil) {
        id <MTLRenderCommandEncoder> encoder = [commandBuffer renderCommandEncoderWithDescriptor:desc];
        ImGui_ImplMetal_NewFrame(desc);
        ImGui::NewFrame();
        
        ImGui::GetFont()->Scale = 15.f / ImGui::GetFont()->FontSize;
        
        if (MenDeal) {
            ImGui::SetNextWindowPos(ImVec2(50, 50), ImGuiCond_FirstUseEver);
            ImGui::SetNextWindowSize(ImVec2(300, 200), ImGuiCond_FirstUseEver);
            ImGui::Begin("Standoff 2 Mod Menu", nullptr, ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoTitleBar);
            ImGui::Text("MENU");
            ImGui::Separator();
            ImGui::Checkbox("WH", &show_wh);
            ImGui::Checkbox("Aimbot", &show_aim);
            ImGui::End();
        }
        
        ImGui::Render();
        ImGui_ImplMetal_RenderDrawData(ImGui::GetDrawData(), commandBuffer, encoder);
        [encoder endEncoding];
        [commandBuffer presentDrawable:view.currentDrawable];
    }
    [commandBuffer commit];
}
- (void)mtkView:(MTKView*)view drawableSizeWillChange:(CGSize)size { }
@end
