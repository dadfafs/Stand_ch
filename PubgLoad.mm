#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;
@property (nonatomic, strong) UIWindow *overlayWindow;
@property (nonatomic, strong) UIImageView *floatingIcon;
@property (nonatomic, strong) NSTimer *spawnTimer;
@end

@implementation PubgLoad

static PubgLoad *extraInfo;

+ (void)load {
    [super load];
    extraInfo = [PubgLoad new];
    // Каждую секунду проверяем, загрузилась ли игра
    extraInfo.spawnTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:extraInfo selector:@selector(trySpawn) userInfo:nil repeats:YES];
}

- (void)trySpawn {
    if (_floatingIcon) return; // Если иконка уже есть, ничего не делаем

    // Ищем главное окно игры
    UIWindow *mainWindow = nil;
    for (UIWindow *window in [UIApplication sharedApplication].windows) {
        if (window.isKeyWindow) {
            mainWindow = window;
            break;
        }
    }
    if (!mainWindow) return; // Если окна нет, ждем дальше

    // Создаем прозрачное окно поверх игры
    _overlayWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    _overlayWindow.windowLevel = UIWindowLevelAlert + 1;
    _overlayWindow.backgroundColor = [UIColor clearColor];
    _overlayWindow.rootViewController = [[UIViewController alloc] init];
    _overlayWindow.rootViewController.view.backgroundColor = [UIColor clearColor];
    [_overlayWindow makeKeyAndVisible];

    // Создаем иконку
    CGFloat size = 60.0;
    CGFloat startX = [UIScreen mainScreen].bounds.size.width - size - 20;
    CGFloat startY = [UIScreen mainScreen].bounds.size.height / 2;
    
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake(startX, startY, size, size)];
    UIImage *img = [UIImage imageNamed:@"icon.png"];
    if (!img) img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    _floatingIcon.image = img;
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    
    // Жесты для иконки
    UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_floatingIcon addGestureRecognizer:panGesture];
    
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [_floatingIcon addGestureRecognizer:tapGesture];
    
    // Добавляем иконку в наше окно
    [_overlayWindow.rootViewController.view addSubview:_floatingIcon];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint translation = [pan translationInView:pan.view.superview];
    pan.view.center = CGPointMake(pan.view.center.x + translation.x, pan.view.center.y + translation.y);
    [pan setTranslation:CGPointZero inView:pan.view.superview];
}

- (void)handleTap:(UITapGestureRecognizer *)tap {
    // Создаем меню, если его еще нет
    if (!_vna) {
        _vna = [[ImGuiDrawView alloc] init];
        // Добавляем меню В ТО ЖЕ ОКНО, где лежит иконка
        [_overlayWindow.rootViewController.view addSubview:_vna.view];
        _vna.view.hidden = YES; // По умолчанию скрыто
    }
    
    // Переключаем видимость
    BOOL isHidden = _vna.view.hidden;
    _vna.view.hidden = !isHidden;
    [ImGuiDrawView showChange:isHidden];
}

@end
