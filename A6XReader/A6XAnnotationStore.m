// lang: objc ? file: ios/A6XReader/A6XReader/A6XAnnotationStore.m ? alvo: iPad4 iOS 10.3.x armv7
#import "A6XAnnotationStore.h"

@implementation A6XStroke
- (instancetype)init {
    self = [super init];
    if (self) { _points = [NSMutableArray array]; _width = 3.0; _color = [UIColor blackColor]; }
    return self;
}
@end

@interface A6XAnnotationStore ()
@property (nonatomic, strong) NSMutableDictionary *pages; // NSString(page) -> NSMutableArray strokes
@end

@implementation A6XAnnotationStore

- (instancetype)initWithPDFPath:(NSString *)pdfPath {
    self = [super init];
    if (self) { _pdfPath = [pdfPath copy]; _pages = [NSMutableDictionary dictionary]; [self load]; }
    return self;
}

- (NSString *)sidecarPath {
    return [[self.pdfPath stringByDeletingPathExtension] stringByAppendingPathExtension:@"a6xann.json"];
}

- (NSString *)keyForPage:(NSUInteger)page { return [NSString stringWithFormat:@"%lu", (unsigned long)page]; }

- (NSMutableArray *)strokesForPage:(NSUInteger)page {
    NSString *k = [self keyForPage:page];
    NSMutableArray *arr = self.pages[k];
    if (!arr) { arr = [NSMutableArray array]; self.pages[k] = arr; }
    return arr;
}

- (void)addStroke:(A6XStroke *)stroke page:(NSUInteger)page {
    if (!stroke) return;
    [[self strokesForPage:page] addObject:stroke];
    [self save];
}

- (void)undoLastStrokeForPage:(NSUInteger)page {
    NSMutableArray *arr = [self strokesForPage:page];
    if (arr.count) { [arr removeLastObject]; [self save]; }
}

- (void)clearPage:(NSUInteger)page {
    [self.pages removeObjectForKey:[self keyForPage:page]];
    [self save];
}

- (void)save {
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    for (NSString *k in self.pages) {
        NSArray *strokes = self.pages[k];
        NSMutableArray *arr = [NSMutableArray arrayWithCapacity:strokes.count];
        for (A6XStroke *s in strokes) {
            CGFloat r=0,g=0,b=0,a=1; [s.color getRed:&r green:&g blue:&b alpha:&a];
            NSMutableArray *pts = [NSMutableArray arrayWithCapacity:s.points.count];
            for (NSValue *v in s.points) { CGPoint p = [v CGPointValue]; [pts addObject:@[@(p.x), @(p.y)]]; }
            [arr addObject:@{@"r":@(r),@"g":@(g),@"b":@(b),@"a":@(a),@"w":@(s.width),@"e":@(s.eraser),@"p":pts}];
        }
        out[k] = arr;
    }
    NSData *data = [NSJSONSerialization dataWithJSONObject:out options:0 error:nil];
    if (data) [data writeToFile:[self sidecarPath] atomically:YES];
}

- (void)load {
    NSData *data = [NSData dataWithContentsOfFile:[self sidecarPath]];
    if (!data) return;
    NSDictionary *root = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![root isKindOfClass:[NSDictionary class]]) return;
    [self.pages removeAllObjects];
    for (NSString *k in root) {
        NSArray *arr = root[k];
        if (![arr isKindOfClass:[NSArray class]]) continue;
        NSMutableArray *strokes = [NSMutableArray array];
        for (NSDictionary *d in arr) {
            if (![d isKindOfClass:[NSDictionary class]]) continue;
            A6XStroke *s = [[A6XStroke alloc] init];
            s.color = [UIColor colorWithRed:[d[@"r"] doubleValue] green:[d[@"g"] doubleValue] blue:[d[@"b"] doubleValue] alpha:[d[@"a"] doubleValue]];
            s.width = [d[@"w"] doubleValue] > 0 ? [d[@"w"] doubleValue] : 3.0;
            s.eraser = [d[@"e"] boolValue];
            NSArray *pts = d[@"p"];
            if ([pts isKindOfClass:[NSArray class]]) {
                for (NSArray *pt in pts) {
                    if ([pt isKindOfClass:[NSArray class]] && pt.count >= 2) {
                        [s.points addObject:[NSValue valueWithCGPoint:CGPointMake([pt[0] doubleValue], [pt[1] doubleValue])]];
                    }
                }
            }
            [strokes addObject:s];
        }
        self.pages[k] = strokes;
    }
}
@end
