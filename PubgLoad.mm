#import "PubgLoad.h"
#import <UIKit/UIKit.h>
#import "JHPP.h"
#import "JHDragView.h"
#import "ImGuiLoad.h"
#import "ImGuiDrawView.h"

@interface PubgLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;
@end

@implementation PubgLoad

static PubgLoad *extraInfo;
UIWindow *mainWindow;

+ (void)load
{
    [super load];
    
    // Увеличиваем задержку до 15 секунд, чтобы игра 100% загрузилась в лобби
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        mainWindow = [UIApplication sharedApplication].windows.firstObject;
        
        // Проверяем, что окно существует
        if (mainWindow && mainWindow.rootViewController) {
            extraInfo = [PubgLoad new];
            [extraInfo initTapGes];
        }
    });
}

-(void)initTapGes
{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] init];
    tap.numberOfTapsRequired = 2; // клика
    tap.numberOfTouchesRequired = 3; // пальца
    
    // Вешаем жест на главное окно игры, а не на текущий контроллер
    [mainWindow addGestureRecognizer:tap];
    [tap addTarget:self action:@selector(tapIconView)];
}

-(void)tapIconView
{
    if (!_vna) {
        ImGuiDrawView *vc = [[ImGuiDrawView alloc] init];
        _vna = vc;
    }
 
    [ImGuiDrawView showChange:true];
    
    // Добавляем на главное окно, а не на контроллер
    if (mainWindow && _vna.view) {
        [mainWindow addSubview:_vna.view];
        [mainWindow bringSubviewToFront:_vna.view];
    }
}
@end
