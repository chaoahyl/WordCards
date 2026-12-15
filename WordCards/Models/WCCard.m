//
//  WCCard.m
//  WordCards
//

#import "WCCard.h"

NSInteger const WCCardMaxLevel = 3;

@interface WCCard ()
// 头文件里是 readonly，这里改成 readwrite，只有自己能改
@property (nonatomic, readwrite) NSInteger level;
@property (nonatomic, readwrite) BOOL seen;
@end

@implementation WCCard

- (instancetype)initWithWord:(NSString *)word meaning:(NSString *)meaning example:(NSString *)example {
    self = [super init];
    if (self) {
        _word = [word copy];
        _meaning = [meaning copy];
        _example = [example copy] ?: @"";
    }
    return self;
}

- (WCCardState)state {
    if (!self.seen) {
        return WCCardStateNew;
    }
    switch (self.level) {
        case 0: return WCCardStateWrong;
        case 1: return WCCardStateFamiliar;
        case 2: return WCCardStateKnown;
        default: return WCCardStateMastered;
    }
}

- (void)markKnown {
    self.seen = YES;
    self.level = MIN(self.level + 1, WCCardMaxLevel);
}

- (void)markUnknown {
    self.seen = YES;
    self.level = 0;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<WCCard %@ level=%ld seen=%@>",
            self.word, (long)self.level, self.seen ? @"YES" : @"NO"];
}

#pragma mark - NSSecureCoding

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.word forKey:@"word"];
    [coder encodeObject:self.meaning forKey:@"meaning"];
    [coder encodeObject:self.example forKey:@"example"];
    [coder encodeInteger:self.level forKey:@"level"];
    [coder encodeBool:self.seen forKey:@"seen"];
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    NSString *word = [coder decodeObjectOfClass:[NSString class] forKey:@"word"];
    NSString *meaning = [coder decodeObjectOfClass:[NSString class] forKey:@"meaning"];
    NSString *example = [coder decodeObjectOfClass:[NSString class] forKey:@"example"];
    if (word.length == 0 || meaning.length == 0) {
        return nil;
    }
    self = [self initWithWord:word meaning:meaning example:example];
    if (self) {
        NSInteger level = [coder decodeIntegerForKey:@"level"];
        _level = MAX(0, MIN(level, WCCardMaxLevel));
        _seen = [coder decodeBoolForKey:@"seen"];
    }
    return self;
}

@end
