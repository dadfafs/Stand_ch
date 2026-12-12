// ПРАВИЛЬНЫЙ ПОРЯДОК ИМПОРТОВ ДЛЯ XCODE 26
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import <mach-o/dyld.h>
#import <string>
#import <substrate.h>

// Imgui library
#import "CaptainHook.h"
#import "ImGuiDrawView.h"
#import "imgui.h"
#import "imgui_impl_metal.h"
#import "zzz.h"

// Patch library (должен идти последним)
#import "il2cpp.h"

@interface ImGuiDrawView () <MTKViewDelegate>
@property (nonatomic, strong) id <MTLDevice> device;
@property (nonatomic, strong) id <MTLCommandQueue> commandQueue;
@end

@implementation ImGuiDrawView

static bool show_wh = false;
static bool show_aim = false;
static bool MenDeal = true;

// --- ХУКИ АНТИЧИТА ---

// 1. Отключаем запуск античита
void (*_Install)();
void Install_Hook() {
    // Ничего не делаем. Античит не запустится.
}

// 2. Если проверка системных библиотек все-таки вызвалась - говорим ДА
bool (*_IsSystemDylib)(void* str);
bool IsSystemDylib_Hook(void* str) {
    return true;
}

uint64_t getRealOffset(uint64_t offset){
    return offset; 
}

void setup_anticheat_bypass() {
    Il2CppAttach();
    Il2CppMethod& getClass(const char* namespaze, const char* className);
    uint64_t getMethod(const char* methodName, int argsCount);

    Il2CppMethod methodAccess("Project.Plugins_d.dll");

    // Хукаем Install (отключаем сканер)
    uint64_t installOffset = methodAccess.getClass("Axlebolt.Standoff.Anitcheat", "SRIosAc").getMethod("Install", 0);
    MSHookFunction((void *)getRealOffset(installOffset), (void *)Install_Hook, (void **)&_Install);

    // Хукаем IsSystemDylib (говорим что мы системный файл)
    uint64_t isSysOffset = methodAccess.getClass("Axlebolt.Standoff.Anitcheat", "SRIosAc").getMethod("IsSystemDylib", 1);
    MSHookFunction((void *)getRealOffset(isSysOffset), (void *)IsSystemDylib_Hook, (void **)&_IsSystemDylib);
}

// --- КОНЕЦ ХУКОВ ---

- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];

    _device = MTLCreateSystemDefaultDevice();
    _commandQueue = [_device newCommandQueue];

    if (!self.device) abort();

    IMGUI_CHECKVERSION();
    ImGui::CreateContext();
    ImGuiIO& io = ImGui::GetIO(); (void)io;

    ImGui::StyleColorsClassic();
    
    ImFont* font = io.Fonts->AddFontFromMemoryCompressedTTF((void*)zzz_compressed_data, zzz_compressed_size, 60.0f, NULL, io.Fonts->GetGlyphRangesVietnamese());
    
    ImGui_ImplMetal_Init(_device);

    // Запускаем байпас при инициализации меню
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        setup_anticheat_bypass();
    });

    return self;
}

+ (void)showChange:(BOOL)open { MenDeal = open; }
- (MTKView *)mtkView { return (MTKView *)self.view; }

- (void)loadView {
    CGFloat w = [UIScreen mainScreen].bounds.size.width;
    CGFloat h = [UIScreen mainScreen].bounds.size.height;
    self.view = [[MTKView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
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
    CGPoint touchLocation = [anyTouch locationInView:self.view];
    ImGuiIO &io = ImGui::GetIO();
    io.MousePos = ImVec2(touchLocation.x, touchLocation.y);
    BOOL hasActiveTouch = NO;
    for (UITouch *touch in event.allTouches) {
        if (touch.phase != UITouchPhaseEnded && touch.phase != UITouchPhaseCancelled) {
            hasActiveTouch = YES; break;
        }
    }
    io.MouseDown[0] = hasActiveTouch;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { [self updateIOWithTouchEvent:event]; }

- (void)drawInMTKView:(MTKView*)view {
    ImGuiIO& io = ImGui::GetIO();
    io.DisplaySize.x = view.bounds.size.width;
    io.DisplaySize.y = view.bounds.size.height;
    CGFloat framebufferScale = view.window.screen.scale ?: UIScreen.mainScreen.scale;
    io.DisplayFramebufferScale = ImVec2(framebufferScale, framebufferScale);
    io.DeltaTime = 1 / float(view.preferredFramesPerSecond ?: 120);
    
    id<MTLCommandBuffer> commandBuffer = [self.commandQueue commandBuffer];

    if (MenDeal) [self.view setUserInteractionEnabled:YES];
    else [self.view setUserInteractionEnabled:NO];

    MTLRenderPassDescriptor* renderPassDescriptor = view.currentRenderPassDescriptor;
    if (renderPassDescriptor != nil) {
        id <MTLRenderCommandEncoder> renderEncoder = [commandBuffer renderCommandEncoderWithDescriptor:renderPassDescriptor];
        ImGui_ImplMetal_NewFrame(renderPassDescriptor);
        ImGui::NewFrame();
        
        ImFont* font = ImGui::GetFont();
        font->Scale = 15.f / font->FontSize;
        
        if (MenDeal) {
            ImGui::SetNextWindowPos(ImVec2(50, 50), ImGuiCond_FirstUseEver);
            ImGui::SetNextWindowSize(ImVec2(300, 200), ImGuiCond_FirstUseEver);
            ImGui::Begin("Standoff 2 Mod Menu", &MenDeal);
            ImGui::Checkbox("WH", &show_wh);
            ImGui::Checkbox("Aimbot", &show_aim);
            ImGui::End();
        }
        
        ImGui::Render();
        ImDrawData* draw_data = ImGui::GetDrawData();
        ImGui_ImplMetal_RenderDrawData(draw_data, commandBuffer, renderEncoder);
        [renderEncoder endEncoding];
        [commandBuffer presentDrawable:view.currentDrawable];
    }
    [commandBuffer commit];
}
- (void)mtkView:(MTKView*)view drawableSizeWillChange:(CGSize)size { }
@end
