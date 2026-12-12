#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) UIImageView *floatingIcon;
@end

@implementation PubgLoad

static PubgLoad *extraInfo;

+ (void)load {
    [super load];
    extraInfo = [PubgLoad new];
    // Запускаем таймер, который будет проверять каждую секунду: "А не появилось ли окно игры?"
    [NSTimer scheduledTimerWithTimeInterval:1.0 target:extraInfo selector:@selector(checkAndSpawn) userInfo:nil repeats:YES];
}

- (void)checkAndSpawn {
    if (_floatingIcon) return; // Уже создали

    // Ищем любое активное окно
    UIWindow *mainWindow = nil;
    for (UIWindow *window in [UIApplication sharedApplication].windows) {
        if (window.isKeyWindow) {
            mainWindow = window;
            break;
        }
    }
    if (!mainWindow) return;

    // Создаем прозрачное окно поверх игры
    _overlayWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    _overlayWindow.windowLevel = UIWindowLevelAlert + 1; // Самый высокий уровень (поверх всего)
    _overlayWindow.backgroundColor = [UIColor clearColor];
    _overlayWindow.rootViewController = [[UIViewController alloc] init];
    _overlayWindow.rootViewController.view.backgroundColor = [UIColor clearColor];
    [_overlayWindow makeKeyAndVisible];

    // Создаем иконку Леона
    CGFloat size = 60.0;
    CGFloat startX = [UIScreen mainScreen].bounds.size.width - size - 20;
    CGFloat startY = [UIScreen mainScreen].bounds.size.height / 2;
    
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake(startX, startY, size, size)];
    UIImage *img = [UIImage imageNamed:@"icon.png"];
    if (!img) img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    _floatingIcon.image = img;
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    
    // Перетаскивание
    UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_floatingIcon addGestureRecognizer:panGesture];
    
    // Нажатие (тумблер меню)
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [_floatingIcon addGestureRecognizer:tapGesture];
    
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
    }
    
    BOOL isHidden = _vna.view.hidden;
    _vna.view.hidden = !isHidden;
    [ImGuiDrawView showChange:isHidden];
}

@end
