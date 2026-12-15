//
//  WCProgressStore.m
//  WordCards
//

#import "WCProgressStore.h"
#import <os/log.h>

@implementation WCProgressStore

+ (NSURL *)defaultFileURL {
    NSURL *support = [[NSFileManager defaultManager] URLsForDirectory:NSApplicationSupportDirectory
                                                            inDomains:NSUserDomainMask].firstObject;
    return [[support URLByAppendingPathComponent:@"WordCards" isDirectory:YES]
            URLByAppendingPathComponent:@"progress.archive"];
}

- (instancetype)initWithFileURL:(NSURL *)fileURL {
    self = [super init];
    if (self) {
        _fileURL = fileURL;
        _decks = [self loadDecks];
    }
    return self;
}

- (NSArray<WCDeck *> *)loadDecks {
    NSData *data = [NSData dataWithContentsOfURL:self.fileURL];
    if (data) {
        NSError *error = nil;
        NSArray<WCDeck *> *decks = [NSKeyedUnarchiver unarchivedArrayOfObjectsOfClass:[WCDeck class]
                                                                             fromData:data
                                                                                error:&error];
        if (decks.count > 0) {
            return decks;
        }
        // 读不出来：先把坏文件改名留着，别被下一次保存覆盖掉
        os_log(OS_LOG_DEFAULT, "[WordCards] 进度文件读不出来，改用自带词表：%{public}@", error.localizedDescription);
        NSURL *broken = [self.fileURL URLByAppendingPathExtension:@"broken"];
        NSFileManager *fm = [NSFileManager defaultManager];
        [fm removeItemAtURL:broken error:nil];
        [fm moveItemAtURL:self.fileURL toURL:broken error:nil];
    }
    return [WCDeck bundledDecks];
}

- (BOOL)saveWithError:(NSError **)error {
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self.decks
                                         requiringSecureCoding:YES
                                                         error:error];
    if (data == nil) {
        return NO;
    }
    NSURL *folder = [self.fileURL URLByDeletingLastPathComponent];
    if (![[NSFileManager defaultManager] createDirectoryAtURL:folder
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:error]) {
        return NO;
    }
    return [data writeToURL:self.fileURL options:NSDataWritingAtomic error:error];
}

- (void)save {
    NSError *error = nil;
    if (![self saveWithError:&error]) {
        os_log(OS_LOG_DEFAULT, "[WordCards] 保存失败：%{public}@", error.localizedDescription);
    }
}

@end
