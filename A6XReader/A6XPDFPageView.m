// lang: objc ? file: ios/A6XReader/A6XReader/A6XPDFPageView.m ? alvo: iPad4 iOS 10.3.x armv7
#import "A6XPDFPageView.h"
#import "A6XAnnotationStore.h"
#import <CoreGraphics/CoreGraphics.h>

@implementation A6XPDFPageView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) { self.backgroundColor = [UIColor whiteColor]; _scale = 1.0; _pageIndex = 1; }
    return self;
}

- (CGSize)contentSize {
    if (!self.pdfDocument || self.pageIndex < 1) return CGSizeMake(320, 480);
    CGPDFPageRef page = CGPDFDocumentGetPage(self.pdfDocument, self.pageIndex);
    if (!page) return CGSizeMake(320, 480);
    CGRect rect = CGPDFPageGetBoxRect(page, kCGPDFCropBox);
    if (CGRectIsEmpty(rect)) rect = CGPDFPageGetBoxRect(page, kCGPDFMediaBox);
    return CGSizeMake(rect.size.width * self.scale, rect.size.height * self.scale);
}

- (void)reload {
    CGSize s = [self contentSize];
    self.frame = CGRectMake(0, 0, s.width, s.height);
    [self setNeedsDisplay];
}

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(ctx, [UIColor whiteColor].CGColor);
    CGContextFillRect(ctx, rect);
    if (!self.pdfDocument || self.pageIndex < 1) return;
    CGPDFPageRef page = CGPDFDocumentGetPage(self.pdfDocument, self.pageIndex);
    if (!page) return;
    CGRect box = CGPDFPageGetBoxRect(page, kCGPDFCropBox);
    if (CGRectIsEmpty(box)) box = CGPDFPageGetBoxRect(page, kCGPDFMediaBox);
    CGContextSaveGState(ctx);
    CGContextTranslateCTM(ctx, 0, box.size.height * self.scale);
    CGContextScaleCTM(ctx, self.scale, -self.scale);
    CGContextDrawPDFPage(ctx, page);
    CGContextRestoreGState(ctx);
}
@end
