//
//  WCCardCell.m
//  WordCards
//

#import "WCCardCell.h"
#import "WCCardStyle.h"

@interface WCCardCell ()
@property (nonatomic, strong) UILabel *label;
@property (nonatomic, strong, nullable) WCCard *card;
@property (nonatomic) BOOL showingMeaning;
@end

@implementation WCCardCell

+ (NSString *)reuseIdentifier {
    return @"WCCardCell";
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentView.layer.cornerRadius = 12;
        self.contentView.layer.borderWidth = 1.5;

        _label = [[UILabel alloc] init];
        _label.translatesAutoresizingMaskIntoConstraints = NO;
        _label.textAlignment = NSTextAlignmentCenter;
        _label.numberOfLines = 2;
        _label.adjustsFontSizeToFitWidth = YES;
        _label.minimumScaleFactor = 0.6;
        [self.contentView addSubview:_label];

        [NSLayoutConstraint activateConstraints:@[
            [_label.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:6],
            [_label.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-6],
            [_label.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        ]];
        self.isAccessibilityElement = YES;
    }
    return self;
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.showingMeaning = NO;
}

- (void)configureWithCard:(WCCard *)card {
    self.card = card;
    UIColor *color = WCCardStateColor(card.state);
    self.contentView.backgroundColor = [color colorWithAlphaComponent:0.12];
    self.contentView.layer.borderColor = [color colorWithAlphaComponent:0.55].CGColor;
    [self updateLabel];
}

- (void)updateLabel {
    if (self.showingMeaning) {
        self.label.text = self.card.meaning;
        self.label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    } else {
        self.label.text = self.card.word;
        self.label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    }
    self.accessibilityLabel = self.label.text;
    self.accessibilityValue = WCCardStateTitle(self.card.state);
}

- (void)flip {
    self.showingMeaning = !self.showingMeaning;
    UIViewAnimationOptions options = self.showingMeaning ? UIViewAnimationOptionTransitionFlipFromRight
                                                         : UIViewAnimationOptionTransitionFlipFromLeft;
    [UIView transitionWithView:self.contentView duration:0.35 options:options animations:^{
        [self updateLabel];
    } completion:nil];
}

// 深色模式切换时，CGColor 不会自己跟着变，要重新设一次
- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    if (self.card) {
        [self configureWithCard:self.card];
    }
}

@end
