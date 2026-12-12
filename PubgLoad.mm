#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "ImGuiDrawView.h"

@implementation PubgLoad
+ (void)load {
    [super load];
    // Ждем 10 секунд, чтобы движок игры точно загрузился
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(10 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *window = [UIApplication sharedApplication].windows.firstObject;
        if (!window) return;
        
        ImGuiDrawView *vc = [[ImGuiDrawView alloc] init];
        vc.view.hidden = NO; // Сразу показываем
        [window addSubview:vc.view];
        [window bringSubviewToFront:vc.view];
        [ImGuiDrawView showChange:YES]; // Включаем меню
    });
}
@end
