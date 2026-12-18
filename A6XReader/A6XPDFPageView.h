// lang: objc ? file: ios/A6XReader/A6XReader/A6XPDFPageView.h ? alvo: iPad4 iOS 10.3.x armv7
#import <UIKit/UIKit.h>
@class A6XAnnotationStore;

@interface A6XPDFPageView : UIView
@property (nonatomic, assign) CGPDFDocumentRef pdfDocument; // not owned
@property (nonatomic, assign) NSUInteger pageIndex; // 1-based
@property (nonatomic, assign) CGFloat scale;
@property (nonatomic, strong) A6XAnnotationStore *store;
- (void)reload;
- (CGSize)contentSize;
@end
