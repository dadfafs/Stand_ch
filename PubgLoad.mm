#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;
@property (nonatomic, strong) UIImageView *floatingIcon;
@property (nonatomic, strong) NSTimer *spawnTimer;
@end

@implementation PubgLoad

static PubgLoad *extraInfo;

+ (void)load
{
    [super load];
    extraInfo = [PubgLoad new];
    // Запускаем таймер, который будет пытаться создать иконку каждые 2 секунды, пока не получится
    extraInfo.spawnTimer = [NSTimer scheduledTimerWithTimeInterval:2.0 target:extraInfo selector:@selector(trySpawn) userInfo:nil repeats:YES];
}

- (void)trySpawn {
    // Берем активное окно (с ним точно не промахнемся)
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    if (!window) {
        for (UIWindow *w in [UIApplication sharedApplication].windows) {
            if (w.isKeyWindow) { window = w; break; }
        }
    }
    if (!window) return;

    if (_floatingIcon) {
        [window bringSubviewToFront:_floatingIcon];
        return; 
    }

    // Создаем кнопку
    CGFloat size = 60.0;
    CGFloat startX = window.bounds.size.width - size - 20;
    CGFloat startY = window.bounds.size.height / 2;
    
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake(startX, startY, size, size)];
    UIImage *img = [UIImage imageNamed:@"icon.png"];
    if (!img) img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    _floatingIcon.image = img;
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    
    UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_floatingIcon addGestureRecognizer:panGesture];
    
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [_floatingIcon addGestureRecognizer:tapGesture];
    
    [window addSubview:_floatingIcon];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint translation = [pan translationInView:pan.view.superview];
    pan.view.center = CGPointMake(pan.view.center.x + translation.x, pan.view.center.y + translation.y);
    [pan setTranslation:CGPointZero inView:pan.view.superview];
}

- (void)handleTap:(UITapGestureRecognizer *)tap {
    if (!_vna) {
        _vna = [[ImGuiDrawView alloc] init];
        UIWindow *window = [UIApplication sharedApplication].keyWindow;
        [window addSubview:_vna.view];
    }
    
    _vna.view.hidden = !_vna.view.hidden;
    [ImGuiDrawView showChange:!_vna.view.hidden];
}

@end
