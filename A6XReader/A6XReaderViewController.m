// lang: objc ? file: ios/A6XReader/A6XReader/A6XReaderViewController.m ? alvo: iPad4 iOS 10.3.x armv7
#import "A6XReaderViewController.h"
#import "A6XPDFPageView.h"
#import "A6XAnnotationCanvasView.h"
#import "A6XDrawingOverlayView.h"
#import "A6XAnnotationStore.h"
#include <math.h>

@interface A6XReaderViewController () <UIScrollViewDelegate>
@property (nonatomic, strong) NSString *pdfPath;
@property (nonatomic, assign) CGPDFDocumentRef pdf;
@property (nonatomic, strong) A6XAnnotationStore *store;
@property (nonatomic, strong) UIScrollView *scroll;
@property (nonatomic, strong) A6XPDFPageView *pageView;
@property (nonatomic, strong) A6XAnnotationCanvasView *canvas;
@property (nonatomic, strong) A6XDrawingOverlayView *overlay;
@property (nonatomic, assign) NSUInteger currentPage;
@property (nonatomic, assign) NSUInteger totalPages;
@property (nonatomic, assign) CGFloat baseScale;
@property (nonatomic, strong) UILabel *pageLabel;
@property (nonatomic, strong) UISegmentedControl *toolSeg;
@property (nonatomic, strong) UISlider *widthSlider;
@property (nonatomic, strong) UISlider *palmSlider;
@property (nonatomic, strong) UISwitch *palmSwitch;
@property (nonatomic, strong) UISwitch *singleFingerSwitch;
@property (nonatomic, strong) NSArray *colorButtons;
@property (nonatomic, strong) UIColor *currentColor;
@end

@implementation A6XReaderViewController

- (instancetype)initWithPDFPath:(NSString *)path {
    self = [super initWithNibName:nil bundle:nil];
    if (self) { _pdfPath = [path copy]; _currentPage = 1; _currentColor = [UIColor colorWithRed:0.1 green:0.2 blue:0.8 alpha:1]; }
    return self;
}

- (void)dealloc {
    if (_pdf) CGPDFDocumentRelease(_pdf);
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithWhite:0.92 alpha:1];
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.title = [[self.pdfPath lastPathComponent] stringByDeletingPathExtension];

    NSURL *url = [NSURL fileURLWithPath:self.pdfPath];
    self.pdf = CGPDFDocumentCreateWithURL((__bridge CFURLRef)url);
    self.totalPages = self.pdf ? CGPDFDocumentGetNumberOfPages(self.pdf) : 0;
    self.store = [[A6XAnnotationStore alloc] initWithPDFPath:self.pdfPath];

    [self loadLastPosition];
    [self buildUI];
    [self loadPage:self.currentPage];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onAnnotationsChanged) name:@"A6XAnnotationsChanged" object:nil];
}

- (NSString *)posKey { return [@"a6x.page." stringByAppendingString:[self.pdfPath lastPathComponent]]; }
- (void)loadLastPosition {
    NSInteger p = [[NSUserDefaults standardUserDefaults] integerForKey:[self posKey]];
    if (p >= 1 && p <= (NSInteger)self.totalPages) self.currentPage = (NSUInteger)p;
}
- (void)saveLastPosition {
    [[NSUserDefaults standardUserDefaults] setInteger:(NSInteger)self.currentPage forKey:[self posKey]];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)buildUI {
    CGFloat barH = 88;
    UIView *toolbar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, barH)];
    toolbar.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleBottomMargin;
    toolbar.backgroundColor = [UIColor colorWithWhite:0.97 alpha:1];
    [self.view addSubview:toolbar];

    self.toolSeg = [[UISegmentedControl alloc] initWithItems:@[@"Caneta",@"Marca",@"Borracha",@"Mover"]];
    self.toolSeg.selectedSegmentIndex = 0;
    self.toolSeg.frame = CGRectMake(8, 8, 320, 30);
    [self.toolSeg addTarget:self action:@selector(toolChanged) forControlEvents:UIControlEventValueChanged];
    [toolbar addSubview:self.toolSeg];

    NSArray *colors = @[[UIColor blackColor],
                        [UIColor colorWithRed:0.1 green:0.2 blue:0.8 alpha:1],
                        [UIColor colorWithRed:0.85 green:0.1 blue:0.1 alpha:1],
                        [UIColor colorWithRed:0.1 green:0.55 blue:0.2 alpha:1],
                        [UIColor colorWithRed:1 green:0.85 blue:0.1 alpha:1]];
    NSMutableArray *btns = [NSMutableArray array];
    CGFloat x = 336;
    for (UIColor *c in colors) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(x, 8, 30, 30);
        b.backgroundColor = c;
        b.layer.borderColor = [UIColor darkGrayColor].CGColor;
        b.layer.borderWidth = 1;
        b.layer.cornerRadius = 15;
        [b addTarget:self action:@selector(colorTap:) forControlEvents:UIControlEventTouchUpInside];
        [toolbar addSubview:b]; [btns addObject:b]; x += 36;
    }
    self.colorButtons = btns;
    [self updateColorSelection];

    UIButton *undo = [UIButton buttonWithType:UIButtonTypeSystem];
    [undo setTitle:@"Desfazer" forState:UIControlStateNormal];
    undo.frame = CGRectMake(x + 8, 8, 70, 30);
    [undo addTarget:self action:@selector(undoTap) forControlEvents:UIControlEventTouchUpInside];
    [toolbar addSubview:undo];

    UIButton *clear = [UIButton buttonWithType:UIButtonTypeSystem];
    [clear setTitle:@"Limpar" forState:UIControlStateNormal];
    clear.frame = CGRectMake(x + 84, 8, 60, 30);
    [clear addTarget:self action:@selector(clearTap) forControlEvents:UIControlEventTouchUpInside];
    [toolbar addSubview:clear];

    self.pageLabel = [[UILabel alloc] initWithFrame:CGRectMake(self.view.bounds.size.width - 220, 8, 212, 30)];
    self.pageLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.pageLabel.textAlignment = NSTextAlignmentRight;
    self.pageLabel.font = [UIFont systemFontOfSize:14];
    [toolbar addSubview:self.pageLabel];

    UILabel *wLbl = [[UILabel alloc] initWithFrame:CGRectMake(8, 48, 58, 28)];
    wLbl.text = @"Tra?o"; wLbl.font = [UIFont systemFontOfSize:13]; [toolbar addSubview:wLbl];
    self.widthSlider = [[UISlider alloc] initWithFrame:CGRectMake(62, 46, 120, 30)];
    self.widthSlider.minimumValue = 1; self.widthSlider.maximumValue = 24; self.widthSlider.value = 3;
    [self.widthSlider addTarget:self action:@selector(widthChanged) forControlEvents:UIControlEventValueChanged];
    [toolbar addSubview:self.widthSlider];

    UILabel *pLbl = [[UILabel alloc] initWithFrame:CGRectMake(200, 48, 90, 28)];
    pLbl.text = @"Rejeitar palma"; pLbl.font = [UIFont systemFontOfSize:13]; [toolbar addSubview:pLbl];
    self.palmSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(292, 46, 50, 30)];
    self.palmSwitch.on = YES;
    [self.palmSwitch addTarget:self action:@selector(palmChanged) forControlEvents:UIControlEventValueChanged];
    [toolbar addSubview:self.palmSwitch];

    self.palmSlider = [[UISlider alloc] initWithFrame:CGRectMake(360, 46, 120, 30)];
    self.palmSlider.minimumValue = 8; self.palmSlider.maximumValue = 60; self.palmSlider.value = 28;
    [self.palmSlider addTarget:self action:@selector(palmChanged) forControlEvents:UIControlEventValueChanged];
    [toolbar addSubview:self.palmSlider];

    UILabel *sLbl = [[UILabel alloc] initWithFrame:CGRectMake(500, 48, 90, 28)];
    sLbl.text = @"1 dedo desenha"; sLbl.font = [UIFont systemFontOfSize:13]; [toolbar addSubview:sLbl];
    self.singleFingerSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(594, 46, 50, 30)];
    self.singleFingerSwitch.on = YES;
    [self.singleFingerSwitch addTarget:self action:@selector(palmChanged) forControlEvents:UIControlEventValueChanged];
    [toolbar addSubview:self.singleFingerSwitch];

    UIButton *prev = [UIButton buttonWithType:UIButtonTypeSystem]; [prev setTitle:@"?" forState:UIControlStateNormal];
    prev.frame = CGRectMake(self.view.bounds.size.width - 320, 46, 36, 30); prev.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [prev addTarget:self action:@selector(prevPage) forControlEvents:UIControlEventTouchUpInside]; [toolbar addSubview:prev];
    UIButton *next = [UIButton buttonWithType:UIButtonTypeSystem]; [next setTitle:@"?" forState:UIControlStateNormal];
    next.frame = CGRectMake(self.view.bounds.size.width - 280, 46, 36, 30); next.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [next addTarget:self action:@selector(nextPage) forControlEvents:UIControlEventTouchUpInside]; [toolbar addSubview:next];
    UIButton *go = [UIButton buttonWithType:UIButtonTypeSystem]; [go setTitle:@"Ir..." forState:UIControlStateNormal];
    go.frame = CGRectMake(self.view.bounds.size.width - 240, 46, 40, 30); go.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [go addTarget:self action:@selector(gotoPageTap) forControlEvents:UIControlEventTouchUpInside]; [toolbar addSubview:go];

    self.scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, barH, self.view.bounds.size.width, self.view.bounds.size.height - barH)];
    self.scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.scroll.delegate = self;
    self.scroll.minimumZoomScale = 0.5;
    self.scroll.maximumZoomScale = 4.0;
    self.scroll.backgroundColor = [UIColor colorWithWhite:0.88 alpha:1];
    self.scroll.bouncesZoom = YES;
    [self.view addSubview:self.scroll];

    self.pageView = [[A6XPDFPageView alloc] initWithFrame:CGRectZero];
    self.pageView.pdfDocument = self.pdf;
    [self.scroll addSubview:self.pageView];

    self.canvas = [[A6XAnnotationCanvasView alloc] initWithFrame:CGRectZero];
    self.canvas.store = self.store;
    [self.pageView addSubview:self.canvas];

    self.overlay = [[A6XDrawingOverlayView alloc] initWithFrame:CGRectZero];
    self.overlay.store = self.store;
    [self.pageView addSubview:self.overlay];

    UITapGestureRecognizer *twoTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(doubleTap:)];
    twoTap.numberOfTapsRequired = 2;
    twoTap.numberOfTouchesRequired = 1;
    [self.scroll addGestureRecognizer:twoTap];

    [self applyToolState];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layoutPage];
}

- (void)layoutPage {
    if (!self.pdf) return;
    CGSize c = [self.pageView contentSize];
    self.pageView.frame = CGRectMake(0, 0, c.width, c.height);
    self.canvas.frame = self.pageView.bounds;
    self.overlay.frame = self.pageView.bounds;
    self.scroll.contentSize = c;
    [self centerPage];
}

- (void)centerPage {
    CGSize b = self.scroll.bounds.size;
    CGSize c = self.scroll.contentSize;
    CGFloat x = c.width < b.width ? (b.width - c.width) / 2.0 : 0;
    CGFloat y = c.height < b.height ? (b.height - c.height) / 2.0 : 0;
    self.scroll.contentInset = UIEdgeInsetsMake(y, x, y, x);
}

- (void)loadPage:(NSUInteger)page {
    if (!self.pdf || self.totalPages == 0) { self.pageLabel.text = @"PDF inv?lido"; return; }
    if (page < 1) page = 1;
    if (page > self.totalPages) page = self.totalPages;
    self.currentPage = page;
    CGPDFPageRef pg = CGPDFDocumentGetPage(self.pdf, page);
    CGRect box = pg ? CGPDFPageGetBoxRect(pg, kCGPDFCropBox) : CGRectMake(0,0,612,792);
    if (CGRectIsEmpty(box)) box = pg ? CGPDFPageGetBoxRect(pg, kCGPDFMediaBox) : CGRectMake(0,0,612,792);
    CGFloat availW = self.scroll.bounds.size.width - 24;
    if (availW < 100) availW = self.view.bounds.size.width - 24;
    self.baseScale = availW / MAX(box.size.width, 1);
    self.scroll.zoomScale = 1.0;
    self.pageView.scale = self.baseScale;
    self.pageView.pageIndex = page;
    self.canvas.pageIndex = page;
    self.overlay.pageIndex = page;
    [self.pageView reload];
    [self layoutPage];
    [self.canvas reload];
    [self.overlay clearTransient];
    self.pageLabel.text = [NSString stringWithFormat:@"P?gina %lu / %lu", (unsigned long)self.currentPage, (unsigned long)self.totalPages];
    [self saveLastPosition];
}

- (void)onAnnotationsChanged { [self.canvas reload]; [self.overlay setNeedsDisplay]; }

- (void)applyToolState {
    NSInteger idx = self.toolSeg.selectedSegmentIndex;
    BOOL drawMode = (idx != 3);
    self.overlay.userInteractionEnabled = drawMode;
    self.scroll.pinchGestureRecognizer.enabled = YES;
    self.overlay.tool = (A6XTool)(drawMode ? idx : 0);
    self.overlay.strokeColor = self.currentColor;
    self.overlay.strokeWidth = self.widthSlider.value;
    self.overlay.palmRejectionEnabled = self.palmSwitch.isOn;
    self.overlay.palmRadiusThreshold = self.palmSlider.value;
    self.overlay.singleFingerDrawing = self.singleFingerSwitch.isOn;
    if (drawMode && self.singleFingerSwitch.isOn) {
        // 1 dedo -> overlay desenha; 2 dedos -> scroll pan/zoom
        self.scroll.panGestureRecognizer.minimumNumberOfTouches = 2;
    } else {
        self.scroll.panGestureRecognizer.minimumNumberOfTouches = 1;
    }
}

- (void)toolChanged { [self applyToolState]; }
- (void)widthChanged { self.overlay.strokeWidth = self.widthSlider.value; if (self.toolSeg.selectedSegmentIndex == 1) [self applyToolState]; }
- (void)palmChanged { [self applyToolState]; }

- (void)colorTap:(UIButton *)btn {
    NSUInteger i = [self.colorButtons indexOfObject:btn];
    NSArray *colors = @[[UIColor blackColor], [UIColor colorWithRed:0.1 green:0.2 blue:0.8 alpha:1], [UIColor colorWithRed:0.85 green:0.1 blue:0.1 alpha:1], [UIColor colorWithRed:0.1 green:0.55 blue:0.2 alpha:1], [UIColor colorWithRed:1 green:0.85 blue:0.1 alpha:1]];
    if (i < colors.count) self.currentColor = colors[i];
    [self updateColorSelection];
    [self applyToolState];
}
- (void)updateColorSelection {
    for (NSUInteger i = 0; i < self.colorButtons.count; i++) {
        UIButton *b = self.colorButtons[i];
        b.layer.borderWidth = [b.backgroundColor isEqual:self.currentColor] ? 3 : 1;
        b.layer.borderColor = [b.backgroundColor isEqual:self.currentColor] ? [UIColor orangeColor].CGColor : [UIColor darkGrayColor].CGColor;
    }
}

- (void)undoTap { [self.store undoLastStrokeForPage:self.currentPage]; [self.canvas reload]; }
- (void)clearTap {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Limpar p?gina" message:@"Remover anota??es desta p?gina?" preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [a addAction:[UIAlertAction actionWithTitle:@"Limpar" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *ac){ [weakSelf.store clearPage:weakSelf.currentPage]; [weakSelf.canvas reload]; }]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)prevPage { if (self.currentPage > 1) [self loadPage:self.currentPage - 1]; }
- (void)nextPage { if (self.currentPage < self.totalPages) [self loadPage:self.currentPage + 1]; }
- (void)gotoPageTap {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Ir para p?gina" message:[NSString stringWithFormat:@"1 a %lu", (unsigned long)self.totalPages] preferredStyle:UIAlertControllerStyleAlert];
    [a addTextFieldWithConfigurationHandler:^(UITextField *tf){ tf.keyboardType = UIKeyboardTypeNumberPad; tf.text = [NSString stringWithFormat:@"%lu",(unsigned long)self.currentPage]; }];
    __weak typeof(self) weakSelf = self;
    [a addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Ir" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *ac){
        NSInteger p = [a.textFields.firstObject.text integerValue];
        if (p >= 1 && p <= (NSInteger)weakSelf.totalPages) [weakSelf loadPage:(NSUInteger)p];
    }]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)doubleTap:(UITapGestureRecognizer *)g {
    if (self.scroll.zoomScale > self.scroll.minimumZoomScale + 0.01) {
        [self.scroll setZoomScale:self.scroll.minimumZoomScale animated:YES];
    } else {
        CGPoint p = [g locationInView:self.pageView];
        CGFloat newZoom = MIN(self.scroll.zoomScale * 2.0, self.scroll.maximumZoomScale);
        CGRect z = CGRectMake(p.x - (self.scroll.bounds.size.width/newZoom)/2.0, p.y - (self.scroll.bounds.size.height/newZoom)/2.0, self.scroll.bounds.size.width/newZoom, self.scroll.bounds.size.height/newZoom);
        [self.scroll zoomToRect:z animated:YES];
    }
}

#pragma mark - UIScrollViewDelegate
- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView { return self.pageView; }
- (void)scrollViewDidZoom:(UIScrollView *)scrollView { [self centerPage]; }
- (void)scrollViewDidEndZooming:(UIScrollView *)scrollView withView:(UIView *)view atScale:(CGFloat)scale {
    CGFloat s = self.baseScale * scale;
    self.pageView.scale = s;
    [self.pageView reload];
    self.canvas.frame = self.pageView.bounds;
    self.overlay.frame = self.pageView.bounds;
    [self.canvas reload];
    self.scroll.contentSize = self.pageView.bounds.size;
    [self centerPage];
}
@end
