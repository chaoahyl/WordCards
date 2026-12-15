//
//  WCProgressStore.h
//  WordCards
//
//  把所有卡组（包括学习进度和自己加的卡片）归档成一个文件。
//

#import <Foundation/Foundation.h>
#import "WCDeck.h"

NS_ASSUME_NONNULL_BEGIN

@interface WCProgressStore : NSObject

@property (nonatomic, copy, readonly) NSArray<WCDeck *> *decks;
@property (nonatomic, strong, readonly) NSURL *fileURL;

/// Application Support/WordCards/progress.archive
+ (NSURL *)defaultFileURL;

/// 文件存在就读文件；没有或读不出来，就用 App 自带的词表
- (instancetype)initWithFileURL:(NSURL *)fileURL;
- (instancetype)init NS_UNAVAILABLE;

- (BOOL)saveWithError:(NSError **)error;
/// 保存，失败只打日志
- (void)save;

@end

NS_ASSUME_NONNULL_END
