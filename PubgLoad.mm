#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) UIImageView *floatingIcon;
@property (nonatomic, strong) ImGuiDrawView *vna;
@end

@implementation PubgLoad
+ (void)load {
    [super load];
    // Ждем 12 секунд, чтобы игра точно прогрузила главное окно
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(12 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *mainWindow = [UIApplication sharedApplication].windows.firstObject;
        if (!mainWindow) return;
        
        PubgLoad *loader = [PubgLoad new];
        [loader createOverlay:mainWindow];
    });
}

- (void)createOverlay:(UIWindow *)mainWindow {
    _overlayWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    _overlayWindow.windowLevel = UIWindowLevelAlert + 1; // Поверх всех окон
    _overlayWindow.backgroundColor = [UIColor clearColor];
    _overlayWindow.rootViewController = [[UIViewController alloc] init];
    _overlayWindow.rootViewController.view.backgroundColor = [UIColor clearColor];
    [_overlayWindow makeKeyAndVisible];

    // Создаем иконку
    CGFloat size = 60.0;
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake([UIScreen mainScreen].bounds.size.width - size - 20, [UIScreen mainScreen].bounds.size.height / 2, size, size)];
    UIImage *img = [UIImage imageNamed:@"icon.png"];
    if (!img) img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    _floatingIcon.image = img;
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    
    // Жесты (движение и нажатие)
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
        _vna.view.hidden = YES; // Изначально меню скрыто
        [ImGuiDrawView showChange:NO];
    }
    
    // Переключаем видимость меню
    BOOL isHidden = _vna.view.hidden;
    _vna.view.hidden = !isHidden;
    [ImGuiDrawView showChange:isHidden];
}
@end
