//
//  WCSelfTest.m
//  WordCards
//

#import "WCSelfTest.h"
#import "WCCard.h"
#import "WCDeck.h"
#import "WCStudySession.h"
#import "WCProgressStore.h"

static NSInteger WCPassed = 0;
static NSInteger WCFailed = 0;

static void WCCheck(BOOL ok, NSString *name) {
    if (ok) {
        WCPassed += 1;
        NSLog(@"[selftest] ok   %@", name);
    } else {
        WCFailed += 1;
        NSLog(@"[selftest] FAIL %@", name);
    }
}

static WCCard *WCMakeCard(NSString *word, NSInteger knownTimes, BOOL wrong) {
    WCCard *card = [[WCCard alloc] initWithWord:word meaning:@"意思" example:nil];
    for (NSInteger i = 0; i < knownTimes; i++) {
        [card markKnown];
    }
    if (wrong) {
        [card markUnknown];
    }
    return card;
}

static NSArray<NSString *> *WCWords(NSArray<WCCard *> *cards) {
    return [cards valueForKey:@"word"];
}

static NSURL *WCTempFileURL(NSString *name) {
    NSURL *folder = [[NSFileManager defaultManager].temporaryDirectory URLByAppendingPathComponent:@"selftest" isDirectory:YES];
    [[NSFileManager defaultManager] createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:nil error:nil];
    NSURL *url = [folder URLByAppendingPathComponent:name];
    [[NSFileManager defaultManager] removeItemAtURL:url error:nil];
    [[NSFileManager defaultManager] removeItemAtURL:[url URLByAppendingPathExtension:@"broken"] error:nil];
    return url;
}

@implementation WCSelfTest

+ (NSInteger)run {
    WCPassed = 0;
    WCFailed = 0;
    [self checkLevels];
    [self checkStudyOrder];
    [self checkSession];
    [self checkArchive];
    [self checkStore];
    [self checkBundledDecks];
    NSLog(@"[selftest] %ld passed, %ld failed", (long)WCPassed, (long)WCFailed);
    return WCFailed;
}

+ (void)checkLevels {
    WCCard *card = WCMakeCard(@"a", 0, NO);
    WCCheck(card.state == WCCardStateNew && card.level == 0, @"新卡片是新词");
    [card markKnown];
    WCCheck(card.state == WCCardStateFamiliar && card.level == 1, @"答对一次：有印象");
    [card markKnown];
    [card markKnown];
    [card markKnown];
    WCCheck(card.state == WCCardStateMastered && card.level == WCCardMaxLevel, @"熟悉程度最多到 3");
    [card markUnknown];
    WCCheck(card.state == WCCardStateWrong && card.level == 0, @"答错回到 0，状态是答错");
}

+ (void)checkStudyOrder {
    NSArray<WCCard *> *cards = @[
        WCMakeCard(@"known", 2, NO),
        WCMakeCard(@"new", 0, NO),
        WCMakeCard(@"mastered", 3, NO),
        WCMakeCard(@"wrong", 1, YES),
        WCMakeCard(@"familiar", 1, NO),
    ];
    NSArray<WCCard *> *order = [WCStudySession studyOrderForCards:cards limit:20];
    WCCheck([WCWords(order) isEqualToArray:@[@"wrong", @"new", @"familiar", @"known"]],
            @"顺序：答错、新词、有印象、认识；不出现已掌握");

    NSArray<WCCard *> *allMastered = @[WCMakeCard(@"x", 3, NO), WCMakeCard(@"y", 3, NO)];
    WCCheck([WCWords([WCStudySession studyOrderForCards:allMastered limit:20]) isEqualToArray:@[@"x", @"y"]],
            @"全部掌握时整组重来");

    NSMutableArray<WCCard *> *many = [NSMutableArray array];
    for (NSInteger i = 0; i < 30; i++) {
        [many addObject:WCMakeCard([NSString stringWithFormat:@"w%ld", (long)i], 0, NO)];
    }
    WCCheck([WCStudySession studyOrderForCards:many limit:WCStudySessionMaxCards].count == 20, @"一轮最多 20 张");
}

+ (void)checkSession {
    WCDeck *deck = [[WCDeck alloc] initWithID:@"t" title:@"测试" symbolName:@"star"
                                        cards:@[WCMakeCard(@"a", 0, NO), WCMakeCard(@"b", 0, NO)]];
    WCStudySession *session = [[WCStudySession alloc] initWithDeck:deck];
    [session answerCurrentCardKnown:YES];
    [session answerCurrentCardKnown:NO];
    WCCheck(session.isFinished && session.knownCount == 1 && session.unknownCount == 1,
            @"一轮结束，认识 1 个、不认识 1 个");
    WCCheck([WCWords(session.missedCards) isEqualToArray:@[@"b"]], @"记下答错的卡片");
    WCCheck(deck.cards[0].level == 1 && deck.cards[1].state == WCCardStateWrong, @"答题结果写回卡组里的卡片");
}

+ (void)checkArchive {
    WCDeck *deck = [[WCDeck alloc] initWithID:@"t" title:@"测试" symbolName:@"star"
                                        cards:@[WCMakeCard(@"a", 2, NO), WCMakeCard(@"b", 1, YES)]];
    NSError *error = nil;
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:@[deck] requiringSecureCoding:YES error:&error];
    NSArray<WCDeck *> *decoded = [NSKeyedUnarchiver unarchivedArrayOfObjectsOfClass:[WCDeck class]
                                                                           fromData:data error:&error];
    WCDeck *copy = decoded.firstObject;
    WCCheck(copy != nil && [copy.title isEqualToString:@"测试"] && copy.cards.count == 2, @"归档再读回来，卡组还在");
    WCCheck(copy.cards[0].level == 2 && copy.cards[1].state == WCCardStateWrong, @"熟悉程度和答错状态都还在");
}

+ (void)checkStore {
    NSURL *url = WCTempFileURL(@"progress.archive");
    WCProgressStore *store = [[WCProgressStore alloc] initWithFileURL:url];
    WCCheck(store.decks.count == 2, @"没有进度文件时用自带词表");
    WCCard *first = store.decks[0].cards[0];
    [first markKnown];
    [store.decks[1] addCard:[[WCCard alloc] initWithWord:@"custom" meaning:@"自己加的" example:nil]];
    NSError *error = nil;
    WCCheck([store saveWithError:&error], @"保存成功");

    WCProgressStore *reopened = [[WCProgressStore alloc] initWithFileURL:url];
    WCCheck(reopened.decks[0].cards[0].level == 1, @"重新打开，进度还在");
    WCCheck([reopened.decks[1].cards.lastObject.word isEqualToString:@"custom"], @"重新打开，自己加的卡片还在");

    [@"not an archive" writeToURL:url atomically:YES encoding:NSUTF8StringEncoding error:nil];
    WCProgressStore *broken = [[WCProgressStore alloc] initWithFileURL:url];
    BOOL keptBroken = [[NSFileManager defaultManager] fileExistsAtPath:[url URLByAppendingPathExtension:@"broken"].path];
    WCCheck(broken.decks.count == 2 && keptBroken, @"文件坏了：改用自带词表，坏文件改名留着");
}

+ (void)checkBundledDecks {
    NSArray<WCDeck *> *decks = [WCDeck bundledDecks];
    BOOL complete = decks.count == 2;
    for (WCDeck *deck in decks) {
        complete = complete && deck.cards.count == 30;
        for (WCCard *card in deck.cards) {
            complete = complete && card.word.length > 0 && card.meaning.length > 0 && card.example.length > 0;
        }
    }
    WCCheck(complete, @"自带两组词，每组 30 个，每张都有意思和例句");
}

@end
