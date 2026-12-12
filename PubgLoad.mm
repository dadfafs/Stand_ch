#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;
@property (nonatomic, strong) UIImageView *floatingIcon;
@end

@implementation PubgLoad

static PubgLoad *extraInfo;

+ (void)load
{
    [super load];
    
    // Ждем 10 секунд, чтобы игра прогрузила окно
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(10 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        extraInfo = [PubgLoad new];
        [extraInfo createIcon];
    });
}

- (void)createIcon {
    UIWindow *window = [UIApplication sharedApplication].windows.firstObject;
    if (!window) return;

    CGFloat size = 60.0;
    CGFloat startX = window.bounds.size.width - size - 20;
    CGFloat startY = window.bounds.size.height / 2;
    
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake(startX, startY, size, size)];
    UIImage *img = [UIImage imageNamed:@"icon.png"];
    if (!img) img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    _floatingIcon.image = img;
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    
    // Перетаскивание
    UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_floatingIcon addGestureRecognizer:panGesture];
    
    // Нажатие
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [_floatingIcon addGestureRecognizer:tapGesture];
    
    [window addSubview:_floatingIcon];
    [window bringSubviewToFront:_floatingIcon];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint translation = [pan translationInView:pan.view.superview];
    pan.view.center = CGPointMake(pan.view.center.x + translation.x, pan.view.center.y + translation.y);
    [pan setTranslation:CGPointZero inView:pan.view.superview];
}

- (void)handleTap:(UITapGestureRecognizer *)tap {
    if (!_vna) {
        _vna = [[ImGuiDrawView alloc] init];
        UIWindow *window = [UIApplication sharedApplication].windows.firstObject;
        [window addSubview:_vna.view];
        // По умолчанию меню скрыто при создании
        _vna.view.hidden = YES;
        [ImGuiDrawView showChange:NO];
    }
    
    // Логика переключателя (если скрыто - показать, если показано - скрыть)
    BOOL isHidden = _vna.view.hidden;
    
    _vna.view.hidden = !isHidden;
    [ImGuiDrawView showChange:isHidden];
}

@end
