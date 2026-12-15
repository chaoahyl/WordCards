//
//  WCProgressRingView.m
//  WordCards
//

#import "WCProgressRingView.h"

static CGFloat const WCRingLineWidth = 4;

@interface WCProgressRingView ()
@property (nonatomic, strong) CAShapeLayer *trackLayer;
@property (nonatomic, strong) CAShapeLayer *progressLayer;
@property (nonatomic, strong) UILabel *percentLabel;
@end

@implementation WCProgressRingView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _trackLayer = [CAShapeLayer layer];
        _progressLayer = [CAShapeLayer layer];
        for (CAShapeLayer *layer in @[_trackLayer, _progressLayer]) {
            layer.fillColor = [UIColor clearColor].CGColor;
            layer.lineWidth = WCRingLineWidth;
            layer.lineCap = kCALineCapRound;
            [self.layer addSublayer:layer];
        }
        _progressLayer.strokeEnd = 0;

        _percentLabel = [[UILabel alloc] init];
        _percentLabel.font = [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightSemibold];
        _percentLabel.textAlignment = NSTextAlignmentCenter;
        _percentLabel.adjustsFontSizeToFitWidth = YES;
        _percentLabel.minimumScaleFactor = 0.7;
        [self addSubview:_percentLabel];
        [self updateColors];
        self.isAccessibilityElement = YES;
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect rect = CGRectInset(self.bounds, WCRingLineWidth / 2, WCRingLineWidth / 2);
    CGPoint center = CGPointMake(CGRectGetMidX(rect), CGRectGetMidY(rect));
    CGFloat radius = MIN(CGRectGetWidth(rect), CGRectGetHeight(rect)) / 2;
    // 从 12 点钟方向开始，顺时针画一圈
    UIBezierPath *path = [UIBezierPath bezierPathWithArcCenter:center radius:radius
                                                    startAngle:-M_PI_2 endAngle:M_PI_2 * 3 clockwise:YES];
    self.trackLayer.frame = self.bounds;
    self.progressLayer.frame = self.bounds;
    self.trackLayer.path = path.CGPath;
    self.progressLayer.path = path.CGPath;
    self.percentLabel.frame = CGRectInset(self.bounds, WCRingLineWidth + 2, WCRingLineWidth + 2);
}

- (void)setProgress:(CGFloat)progress {
    _progress = MAX(0, MIN(progress, 1));
    // 单独的 CALayer 改属性默认就有动画（隐式动画）
    self.progressLayer.strokeEnd = _progress;
    self.percentLabel.text = [NSString stringWithFormat:@"%ld%%", (long)lround(_progress * 100)];
    self.accessibilityLabel = [NSString stringWithFormat:@"熟练度 %@", self.percentLabel.text];
}

- (void)updateColors {
    self.trackLayer.strokeColor = [UIColor systemFillColor].CGColor;
    self.progressLayer.strokeColor = self.tintColor.CGColor;
    self.percentLabel.textColor = [UIColor secondaryLabelColor];
}

- (void)tintColorDidChange {
    [super tintColorDidChange];
    [self updateColors];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    [self updateColors];
}

@end
