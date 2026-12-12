#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "JHPP.h"
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;
@property (nonatomic, strong) UIImageView *floatingIcon;
@end

@implementation PubgLoad

static PubgLoad *extraInfo;
UIWindow *mainWindow;

+ (void)load
{
    [super load];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        mainWindow = [UIApplication sharedApplication].windows.firstObject;
        if (mainWindow) {
            extraInfo = [PubgLoad new];
            [extraInfo setupFloatingButton];
        }
    });
}

-(void)setupFloatingButton
{
    CGFloat size = 60.0; // Маленький размер иконки
    CGFloat startX = [UIScreen mainScreen].bounds.size.width - size - 20;
    CGFloat startY = [UIScreen mainScreen].bounds.size.height / 2;
    
    _floatingIcon = [[UIImageView alloc] initWithFrame:CGRectMake(startX, startY, size, size)];
    
    // Ищем нашу картинку webp
    UIImage *img = [UIImage imageNamed:@"IMG_2635.webp"];
    if (!img) img = [UIImage systemImageNamed:@"gamecontroller.fill"];
    _floatingIcon.image = img;
    
    _floatingIcon.userInteractionEnabled = YES;
    _floatingIcon.contentMode = UIViewContentModeScaleAspectFit;
    
    UIPanGestureRecognizer *panGesture = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [_floatingIcon addGestureRecognizer:panGesture];
    
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [_floatingIcon addGestureRecognizer:tapGesture];
    
    [mainWindow addSubview:_floatingIcon];
    [mainWindow bringSubviewToFront:_floatingIcon];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint translation = [pan translationInView:mainWindow];
    pan.view.center = CGPointMake(pan.view.center.x + translation.x, pan.view.center.y + translation.y);
    [pan setTranslation:CGPointZero inView:mainWindow];
}

- (void)handleTap:(UITapGestureRecognizer *)tap {
    if (!_vna) {
        _vna = [[ImGuiDrawView alloc] init];
        [mainWindow addSubview:_vna.view];
        [mainWindow bringSubviewToFront:_vna.view];
    }
    
    _vna.view.hidden = !_vna.view.hidden;
    [ImGuiDrawView showChange:!_vna.view.hidden];
}

@end
