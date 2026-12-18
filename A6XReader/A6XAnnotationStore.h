// lang: objc ? file: ios/A6XReader/A6XReader/A6XAnnotationStore.h ? alvo: iPad4 iOS 10.3.x armv7
#import <UIKit/UIKit.h>

@interface A6XStroke : NSObject
@property (nonatomic, strong) UIColor *color;
@property (nonatomic, assign) CGFloat width;
@property (nonatomic, strong) NSMutableArray *points; // NSValue(CGPoint)
@property (nonatomic, assign) BOOL eraser;
@end

@interface A6XAnnotationStore : NSObject
@property (nonatomic, strong) NSString *pdfPath;
- (instancetype)initWithPDFPath:(NSString *)pdfPath;
- (NSMutableArray *)strokesForPage:(NSUInteger)page; // A6XStroke
- (void)addStroke:(A6XStroke *)stroke page:(NSUInteger)page;
- (void)undoLastStrokeForPage:(NSUInteger)page;
- (void)clearPage:(NSUInteger)page;
- (void)save;
- (void)load;
@end
