#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) UIImageView *floatingIcon;
@property (nonatomic, strong) ImGuiDrawView *vna;
@end

@implementation PubgLoad

// Глобальная переменная, чтобы объект не удалялся из памяти
static PubgLoad *extraInfo = nil;

+ (void)load {
    [super load];
    
    // Ждем 10 секунд, чтобы игра прогрузила окно
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(10 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // Ищем главное окно
        UIWindow *mainWindow = nil;
        for (UIWindow *window in [UIApplication sharedApplication].windows) {
            if (window.isKeyWindow) {
                mainWindow = window;
                break;
            }
        }
        if (!mainWindow) return;
        
        // СОХРАНЯЕМ объект в статическую переменную, чтобы он не удалился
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
    CGFloat startX = [UIScreen mainScreen].bounds.size.width - size - 20;
    CGFloat startY = [UIScreen mainScreen].bounds.size.height / 2;
    
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake(startX, startY, size, size)];
    
    // Пытаемся загрузить картинку, если нет - используем системную иконку (геймпад)
    UIImage *img = [UIImage imageNamed:@"icon.png"];
    if (!img) {
        img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    }
    _floatingIcon.image = img;
    _floatingIcon.tintColor = [UIColor redColor]; // Красим иконку в красный, чтобы было видно
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    _floatingIcon.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.5]; // Полупрозрачный фон
    _floatingIcon.layer.cornerRadius = size / 2; // Круглая кнопка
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
