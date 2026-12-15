//
//  SceneDelegate.m
//  WordCards
//

#import "SceneDelegate.h"
#import "WCDeckListViewController.h"
#import "WCProgressStore.h"

@interface SceneDelegate ()
@property (nonatomic, strong) WCProgressStore *store;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    if (![scene isKindOfClass:[UIWindowScene class]]) {
        return;
    }
    // 不用 storyboard：窗口和第一个页面都用代码建
    self.store = [[WCProgressStore alloc] initWithFileURL:[WCProgressStore defaultFileURL]];
    WCDeckListViewController *list = [[WCDeckListViewController alloc] initWithStore:self.store];

    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:list];
    [self.window makeKeyAndVisible];
}

- (void)sceneDidEnterBackground:(UIScene *)scene {
    [self.store save];
}

@end
