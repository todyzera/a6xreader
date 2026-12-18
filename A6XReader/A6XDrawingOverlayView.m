// lang: objc ? file: ios/A6XReader/A6XReader/A6XDrawingOverlayView.m ? alvo: iPad4 iOS 10.3.x armv7
#import "A6XDrawingOverlayView.h"
#include <math.h>
#import "A6XAnnotationStore.h"

@interface A6XDrawingOverlayView ()
@property (nonatomic, strong) A6XStroke *current;
@property (nonatomic, strong) UITouch *activeTouch;
@end

@implementation A6XDrawingOverlayView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
        self.multipleTouchEnabled = YES;
        _strokeColor = [UIColor colorWithRed:0.1 green:0.2 blue:0.8 alpha:1.0];
        _strokeWidth = 3.0;
        _tool = A6XToolPen;
        _palmRejectionEnabled = YES;
        _palmRadiusThreshold = 28.0;
        _singleFingerDrawing = YES;
    }
    return self;
}

- (BOOL)isPalm:(UITouch *)touch {
    if (!self.palmRejectionEnabled) return NO;
    // iPad4 capacitive pen/finger share UITouchTypeDirect. majorRadius helps.
    CGFloat r = touch.majorRadius;
    if (r <= 0) return NO;
    return r > self.palmRadiusThreshold;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.activeTouch) return;
    for (UITouch *t in touches) {
        if ([self isPalm:t]) continue;
        self.activeTouch = t;
        self.current = [[A6XStroke alloc] init];
        self.current.eraser = (self.tool == A6XToolEraser);
        if (self.tool == A6XToolHighlighter) {
            CGFloat r=1,g=0.92,b=0.2,a=0.35;
            if (self.strokeColor) {
                CGFloat rr,gg,bb,aa; if ([self.strokeColor getRed:&rr green:&gg blue:&bb alpha:&aa]) { r=rr; g=gg; b=bb; }
            }
            self.current.color = [UIColor colorWithRed:r green:g blue:b alpha:a];
            self.current.width = MAX(self.strokeWidth, 14.0);
        } else if (self.tool == A6XToolEraser) {
            self.current.color = [UIColor clearColor];
            self.current.width = MAX(self.strokeWidth, 18.0);
        } else {
            self.current.color = self.strokeColor ?: [UIColor blackColor];
            self.current.width = self.strokeWidth;
        }
        CGPoint p = [t locationInView:self];
        [self.current.points addObject:[NSValue valueWithCGPoint:p]];
        [self setNeedsDisplay];
        break;
    }
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (!self.activeTouch || !self.current) return;
    if (![touches containsObject:self.activeTouch]) return;
    if ([self isPalm:self.activeTouch]) { [self cancelCurrent]; return; }
    CGPoint p = [self.activeTouch locationInView:self];
    CGPoint last = [[self.current.points lastObject] CGPointValue];
    if (hypot(p.x-last.x, p.y-last.y) < 1.0) return;
    [self.current.points addObject:[NSValue valueWithCGPoint:p]];
    [self setNeedsDisplay];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (!self.activeTouch || ![touches containsObject:self.activeTouch]) return;
    if (self.current && self.current.points.count > 0) {
        [self.store addStroke:self.current page:self.pageIndex];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"A6XAnnotationsChanged" object:self];
    }
    self.current = nil;
    self.activeTouch = nil;
    [self setNeedsDisplay];
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self cancelCurrent];
}

- (void)cancelCurrent {
    self.current = nil;
    self.activeTouch = nil;
    [self setNeedsDisplay];
}

- (void)clearTransient { [self cancelCurrent]; }

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    // When singleFingerDrawing is off, let scroll view handle everything.
    // Caller controls userInteractionEnabled; this is fallback.
    return [super hitTest:point withEvent:event];
}

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    if (!self.current || self.current.points.count < 1) return;
    CGContextSaveGState(ctx);
    CGContextSetLineCap(ctx, kCGLineCapRound);
    CGContextSetLineJoin(ctx, kCGLineJoinRound);
    CGContextSetLineWidth(ctx, self.current.width);
    if (self.current.eraser) {
        CGContextSetBlendMode(ctx, kCGBlendModeClear);
        CGContextSetStrokeColorWithColor(ctx, [UIColor clearColor].CGColor);
    } else {
        CGContextSetStrokeColorWithColor(ctx, self.current.color.CGColor);
    }
    CGPoint p0 = [[self.current.points firstObject] CGPointValue];
    CGContextBeginPath(ctx);
    CGContextMoveToPoint(ctx, p0.x, p0.y);
    for (NSUInteger i = 1; i < self.current.points.count; i++) {
        CGPoint p = [self.current.points[i] CGPointValue];
        CGContextAddLineToPoint(ctx, p.x, p.y);
    }
    CGContextStrokePath(ctx);
    CGContextRestoreGState(ctx);
}
@end
