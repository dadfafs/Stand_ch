//
//  PubgLoad.m
//  pubg
//
//  Created by 李良林 on 2021/2/14.
//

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
 
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // Берем самое первое окно приложения (корневое), чтобы оно не удалялось при загрузке
        mainWindow = [UIApplication sharedApplication].windows.firstObject;
        
        extraInfo = [PubgLoad new];
        [extraInfo initTapGes];
        [extraInfo tapIconView];
        [extraInfo initTapGes2];
        [extraInfo tapIconView2];
    });
}

-(void)initTapGes
{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] init];
    tap.numberOfTapsRequired = 2; // клика
    tap.numberOfTouchesRequired = 3; // пальца
    [[JHPP currentViewController].view addGestureRecognizer:tap];
    [tap addTarget:self action:@selector(tapIconView)];
}

-(void)initTapGes2
{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] init];
    tap.numberOfTapsRequired = 2; // клика
    tap.numberOfTouchesRequired = 2; // пальца
    [[JHPP currentViewController].view addGestureRecognizer:tap];
    [tap addTarget:self action:@selector(tapIconView2)];
}

-(void)tapIconView2
{
    if (!_vna) {
        ImGuiDrawView *vc = [[ImGuiDrawView alloc] init];
        _vna = vc;
    }
 
    [ImGuiDrawView showChange:false];
    
    UIWindow *window = [UIApplication sharedApplication].windows.firstObject;
    if (window) {
        [window.rootViewController.view addSubview:_vna.view];
        [window bringSubviewToFront:_vna.view];
    }
}

-(void)tapIconView
{
    if (!_vna) {
        ImGuiDrawView *vc = [[ImGuiDrawView alloc] init];
        _vna = vc;
    }
 
    [ImGuiDrawView showChange:true];
    
    UIWindow *window = [UIApplication sharedApplication].windows.firstObject;
    if (window) {
        [window.rootViewController.view addSubview:_vna.view];
        [window bringSubviewToFront:_vna.view];
    }
}
@end
