// lang: objc ? file: ios/A6XReader/A6XReader/A6XAnnotationCanvasView.h ? alvo: iPad4 iOS 10.3.x armv7
#import <UIKit/UIKit.h>
@class A6XAnnotationStore;
@interface A6XAnnotationCanvasView : UIView
@property (nonatomic, strong) A6XAnnotationStore *store;
@property (nonatomic, assign) NSUInteger pageIndex;
- (void)reload;
@end
