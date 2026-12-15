//
//  WCCardView.m
//  WordCards
//

#import "WCCardView.h"

/// 拖过这么远就算甩出去
static CGFloat const WCSwipeDistance = 110;
/// 或者松手时够快
static CGFloat const WCSwipeVelocity = 900;

@interface WCCardView ()
@property (nonatomic, strong) UIView *frontView;
@property (nonatomic, strong) UIView *backView;
@property (nonatomic, strong) UILabel *stampLabel;
@property (nonatomic, readwrite) BOOL showingBack;
@property (nonatomic, getter=isLeaving) BOOL leaving;
@end

@implementation WCCardView

- (instancetype)initWithCard:(WCCard *)card {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _card = card;
        self.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
        self.layer.cornerRadius = 24;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.12;
        self.layer.shadowRadius = 16;
        self.layer.shadowOffset = CGSizeMake(0, 8);

        _frontView = [self makeFrontView];
        _backView = [self makeBackView];
        _backView.hidden = YES;
        _stampLabel = [self makeStampLabel];
        for (UIView *face in @[_frontView, _backView]) {
            [self addSubview:face];
            [NSLayoutConstraint activateConstraints:@[
                [face.topAnchor constraintEqualToAnchor:self.topAnchor],
                [face.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
                [face.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
                [face.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            ]];
        }
        [self addSubview:_stampLabel];
        [NSLayoutConstraint activateConstraints:@[
            [_stampLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:24],
            [_stampLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        ]];

        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(flip)]];
        [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)]];

        self.isAccessibilityElement = YES;
        self.accessibilityIdentifier = @"card";
        self.accessibilityLabel = card.word;
    }
    return self;
}

#pragma mark - 正面和背面

- (UILabel *)labelWithFont:(UIFont *)font color:(UIColor *)color {
    UILabel *label = [[UILabel alloc] init];
    label.font = font;
    label.textColor = color;
    label.textAlignment = NSTextAlignmentCenter;
    label.numberOfLines = 0;
    return label;
}

- (UIView *)faceWithLabels:(NSArray<UILabel *> *)labels {
    UIView *face = [[UIView alloc] init];
    face.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:labels];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 20;
    [face addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:face.leadingAnchor constant:24],
        [stack.trailingAnchor constraintEqualToAnchor:face.trailingAnchor constant:-24],
        [stack.centerYAnchor constraintEqualToAnchor:face.centerYAnchor],
    ]];
    return face;
}

- (UIView *)makeFrontView {
    UILabel *word = [self labelWithFont:[UIFont systemFontOfSize:44 weight:UIFontWeightBold]
                                  color:[UIColor labelColor]];
    word.text = self.card.word;
    word.numberOfLines = 1;
    word.adjustsFontSizeToFitWidth = YES;
    word.minimumScaleFactor = 0.5;
    return [self faceWithLabels:@[word]];
}

- (UIView *)makeBackView {
    UILabel *word = [self labelWithFont:[UIFont systemFontOfSize:20 weight:UIFontWeightMedium]
                                  color:[UIColor secondaryLabelColor]];
    word.text = self.card.word;
    UILabel *meaning = [self labelWithFont:[UIFont systemFontOfSize:32 weight:UIFontWeightBold]
                                     color:[UIColor labelColor]];
    meaning.text = self.card.meaning;
    NSMutableArray<UILabel *> *labels = [NSMutableArray arrayWithObjects:word, meaning, nil];
    if (self.card.example.length > 0) {
        UILabel *example = [self labelWithFont:[UIFont systemFontOfSize:19 weight:UIFontWeightRegular]
                                         color:[UIColor secondaryLabelColor]];
        example.text = self.card.example;
        [labels addObject:example];
    }
    return [self faceWithLabels:labels];
}

- (UILabel *)makeStampLabel {
    UILabel *stamp = [[UILabel alloc] init];
    stamp.translatesAutoresizingMaskIntoConstraints = NO;
    stamp.font = [UIFont systemFontOfSize:22 weight:UIFontWeightHeavy];
    stamp.layer.borderWidth = 3;
    stamp.layer.cornerRadius = 8;
    stamp.alpha = 0;
    return stamp;
}

- (void)showStampKnown:(BOOL)known alpha:(CGFloat)alpha {
    UIColor *color = known ? [UIColor systemGreenColor] : [UIColor systemRedColor];
    self.stampLabel.text = known ? @"  认识  " : @"  不认识  ";
    self.stampLabel.textColor = color;
    self.stampLabel.layer.borderColor = color.CGColor;
    self.stampLabel.alpha = alpha;
}

#pragma mark - 翻面

- (void)flip {
    if (self.leaving) {
        return;
    }
    self.showingBack = !self.showingBack;
    UIViewAnimationOptions options = self.showingBack ? UIViewAnimationOptionTransitionFlipFromRight
                                                      : UIViewAnimationOptionTransitionFlipFromLeft;
    [UIView transitionWithView:self duration:0.45 options:options animations:^{
        self.frontView.hidden = self.showingBack;
        self.backView.hidden = !self.showingBack;
    } completion:nil];
    self.accessibilityLabel = self.showingBack ? self.card.meaning : self.card.word;
    if (self.flipHandler) {
        self.flipHandler(self.showingBack);
    }
}

#pragma mark - 拖动

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    if (self.leaving) {
        return;
    }
    CGPoint translation = [pan translationInView:self.superview];
    switch (pan.state) {
        case UIGestureRecognizerStateChanged: {
            CGFloat angle = translation.x / CGRectGetWidth(self.bounds) * 0.35;
            self.transform = CGAffineTransformRotate(
                CGAffineTransformMakeTranslation(translation.x, translation.y * 0.3), angle);
            [self showStampKnown:translation.x > 0 alpha:MIN(fabs(translation.x) / WCSwipeDistance, 1)];
            break;
        }
        case UIGestureRecognizerStateEnded: {
            CGPoint velocity = [pan velocityInView:self.superview];
            BOOL farEnough = fabs(translation.x) > WCSwipeDistance;
            // 快速一甩也算，但甩的方向要和拖的方向一致
            BOOL fastEnough = fabs(velocity.x) > WCSwipeVelocity && translation.x * velocity.x > 0;
            if (farEnough || fastEnough) {
                [self flyOutKnown:translation.x > 0];
            } else {
                [self springBack];
            }
            break;
        }
        case UIGestureRecognizerStateCancelled:
        case UIGestureRecognizerStateFailed:
            [self springBack];
            break;
        default:
            break;
    }
}

- (void)springBack {
    [UIView animateWithDuration:0.45 delay:0 usingSpringWithDamping:0.6 initialSpringVelocity:0.4
                        options:UIViewAnimationOptionAllowUserInteraction animations:^{
        self.transform = CGAffineTransformIdentity;
        self.stampLabel.alpha = 0;
    } completion:nil];
}

- (void)flyOutKnown:(BOOL)known {
    if (self.leaving) {
        return;
    }
    self.leaving = YES;
    [self showStampKnown:known alpha:1];
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];

    CGFloat direction = known ? 1 : -1;
    CGFloat distance = CGRectGetWidth(self.window.bounds) + CGRectGetWidth(self.bounds);
    [UIView animateWithDuration:0.3 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        self.transform = CGAffineTransformRotate(
            CGAffineTransformMakeTranslation(direction * distance, 60), direction * 0.5);
    } completion:^(BOOL finished) {
        [self.delegate cardView:self didFlyOutKnown:known];
    }];
}

@end
