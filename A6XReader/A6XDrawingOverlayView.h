// lang: objc ? file: ios/A6XReader/A6XReader/A6XDrawingOverlayView.h ? alvo: iPad4 iOS 10.3.x armv7
#import <UIKit/UIKit.h>
@class A6XAnnotationStore;

typedef NS_ENUM(NSInteger, A6XTool) {
    A6XToolPen = 0,
    A6XToolHighlighter = 1,
    A6XToolEraser = 2
};

@interface A6XDrawingOverlayView : UIView
@property (nonatomic, strong) A6XAnnotationStore *store;
@property (nonatomic, assign) NSUInteger pageIndex;
@property (nonatomic, assign) A6XTool tool;
@property (nonatomic, strong) UIColor *strokeColor;
@property (nonatomic, assign) CGFloat strokeWidth;
@property (nonatomic, assign) BOOL palmRejectionEnabled;
@property (nonatomic, assign) CGFloat palmRadiusThreshold; // points
@property (nonatomic, assign) BOOL singleFingerDrawing;
- (void)clearTransient;
@end
