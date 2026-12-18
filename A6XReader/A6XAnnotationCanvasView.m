// lang: objc ? file: ios/A6XReader/A6XReader/A6XAnnotationCanvasView.m ? alvo: iPad4 iOS 10.3.x armv7
#import "A6XAnnotationCanvasView.h"
#import "A6XAnnotationStore.h"

@implementation A6XAnnotationCanvasView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) { self.backgroundColor = [UIColor clearColor]; self.opaque = NO; self.userInteractionEnabled = NO; }
    return self;
}
- (void)reload { [self setNeedsDisplay]; }
- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    NSArray *strokes = [self.store strokesForPage:self.pageIndex];
    for (A6XStroke *s in strokes) {
        if (s.points.count < 1) continue;
        CGContextSaveGState(ctx);
        CGContextSetLineCap(ctx, kCGLineCapRound);
        CGContextSetLineJoin(ctx, kCGLineJoinRound);
        CGContextSetLineWidth(ctx, s.width);
        if (s.eraser) {
            CGContextSetBlendMode(ctx, kCGBlendModeClear);
            CGContextSetStrokeColorWithColor(ctx, [UIColor clearColor].CGColor);
        } else {
            CGContextSetBlendMode(ctx, kCGBlendModeNormal);
            CGContextSetStrokeColorWithColor(ctx, s.color.CGColor);
        }
        CGPoint p0 = [[s.points firstObject] CGPointValue];
        CGContextBeginPath(ctx);
        CGContextMoveToPoint(ctx, p0.x, p0.y);
        if (s.points.count == 1) {
            CGContextAddLineToPoint(ctx, p0.x + 0.1, p0.y + 0.1);
        } else {
            for (NSUInteger i = 1; i < s.points.count; i++) {
                CGPoint p = [s.points[i] CGPointValue];
                CGContextAddLineToPoint(ctx, p.x, p.y);
            }
        }
        CGContextStrokePath(ctx);
        CGContextRestoreGState(ctx);
    }
}
@end
