#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import <mach-o/dyld.h>
#import <mach/mach.h>
#import "ImGuiDrawView.h"
#import "il2cpp.h"

// --- БЕЗОПАСНЫЙ ПАТЧ АНТИЧИТА ---
void patch_anticheat_early() {
    Il2CppAttach();
    Il2CppMethod& getClass(const char* namespaze, const char* className);
    uint64_t getMethod(const char* methodName, int argsCount);
    Il2CppMethod methodAccess("Project.Plugins_d.dll");

    // Патчим Install (отключаем сканер) и IsSystemDylib (говорим что мы системные)
    uint64_t installOffset = methodAccess.getClass("Axlebolt.Standoff.Anitcheat", "SRIosAc").getMethod("Install", 0);
    uint64_t isSysOffset = methodAccess.getClass("Axlebolt.Standoff.Anitcheat", "SRIosAc").getMethod("IsSystemDylib", 1);
    
    const char *fileName = "UnityFramework";
    uintptr_t baseAddr = 0;
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, fileName)) {
            baseAddr = _dyld_get_image_vmaddr_slide(i);
            break;
        }
    }
    
    if (baseAddr) {
        mach_port_t port = mach_task_self();
        
        // Патчим Install (RET)
        uintptr_t addr1 = baseAddr + installOffset;
        vm_protect(port, (mach_vm_address_t)addr1, 4, false, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
        unsigned int ret = 0xD65F03C0; 
        vm_write(port, (mach_vm_address_t)addr1, (vm_offset_t)&ret, 4);
        vm_protect(port, (mach_vm_address_t)addr1, 4, false, VM_PROT_READ | VM_PROT_EXECUTE);

        // Патчим IsSystemDylib (mov w0, #1; ret)
        uintptr_t addr2 = baseAddr + isSysOffset;
        vm_protect(port, (mach_vm_address_t)addr2, 8, false, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
        uint32_t code[2] = {0x52800020, 0xD65F03C0};
        vm_write(port, (mach_vm_address_t)addr2, (vm_offset_t)code, 8);
        vm_protect(port, (mach_vm_address_t)addr2, 8, false, VM_PROT_READ | VM_PROT_EXECUTE);
    }
}
// --------------------------------

@interface PubgLoad()
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) UIImageView *floatingIcon;
@property (nonatomic, strong) ImGuiDrawView *vna;
@end

@implementation PubgLoad
static PubgLoad *extraInfo = nil;

+ (void)load {
    [super load];
    
    // 1. ПАТЧИМ АНТИЧИТ ЧЕРЕЗ 5 СЕКУНД (когда движок загрузился, но сканер еще не сработал)
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        patch_anticheat_early();
    });

    // 2. ПОКАЗЫВАЕМ ИКОНКУ ЧЕРЕЗ 12 СЕКУНД
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(12 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *mainWindow = [UIApplication sharedApplication].windows.firstObject;
        if (!mainWindow) return;
        
        extraInfo = [PubgLoad new];
        [extraInfo createOverlay:mainWindow];
    });
}

- (void)createOverlay:(UIWindow *)mainWindow {
    _overlayWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    _overlayWindow.windowLevel = UIWindowLevelAlert + 1;
    _overlayWindow.backgroundColor = [UIColor clearColor];
    _overlayWindow.rootViewController = [[UIViewController alloc] init];
    _overlayWindow.rootViewController.view.backgroundColor = [UIColor clearColor];
    [_overlayWindow makeKeyAndVisible];

    CGFloat size = 60.0;
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake([UIScreen mainScreen].bounds.size.width - size - 20, [UIScreen mainScreen].bounds.size.height / 2, size, size)];
    
    // Временно используем системную иконку геймпада
    UIImage *img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    _floatingIcon.image = img;
    _floatingIcon.tintColor = [UIColor redColor]; 
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    _floatingIcon.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.5];
    _floatingIcon.layer.cornerRadius = size / 2;
    _floatingIcon.clipsToBounds = YES;
    
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [_floatingIcon addGestureRecognizer:pan];
    [_floatingIcon addGestureRecognizer:tap];
    
    [_overlayWindow.rootViewController.view addSubview:_floatingIcon];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint translation = [pan translationInView:pan.view.superview];
    pan.view.center = CGPointMake(pan.view.center.x + translation.x, pan.view.center.y + translation.y);
    [pan setTranslation:CGPointZero inView:pan.view.superview];
}

- (void)handleTap:(UITapGestureRecognizer *)tap {
    if (!_vna) {
        _vna = [[ImGuiDrawView alloc] init];
        [_overlayWindow.rootViewController.view addSubview:_vna.view];
        _vna.view.hidden = YES;
        [ImGuiDrawView showChange:NO];
    }
    
    BOOL isHidden = _vna.view.hidden;
    _vna.view.hidden = !isHidden;
    [ImGuiDrawView showChange:isHidden];
}
@end
