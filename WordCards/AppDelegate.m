//
//  AppDelegate.m
//  WordCards
//

#import "AppDelegate.h"
#if DEBUG
#import "WCSelfTest.h"
#endif

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
#if DEBUG
    // kxbuild run --args "-WCSelfTest"：启动 1 秒后跑一遍自检，结果打在日志里
    // （等一下再跑，kxbuild 开始收日志以后才打出来）
    if ([[NSProcessInfo processInfo].arguments containsObject:@"-WCSelfTest"]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [WCSelfTest run];
        });
    }
#endif
    return YES;
}

#pragma mark - UISceneSession lifecycle

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options {
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}

@end
