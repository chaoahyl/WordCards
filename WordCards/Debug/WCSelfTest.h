//
//  WCSelfTest.h
//  WordCards
//
//  App 内自检（只在 Debug 版本里）。KXBuild 现在加不了单元测试 target，
//  所以用启动参数 -WCSelfTest 在真机上跑，结果用 NSLog 打出来。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WCSelfTest : NSObject

/// 跑完所有检查，返回失败的个数
+ (NSInteger)run;

@end

NS_ASSUME_NONNULL_END
