TARGET := iphone:clang:latest:10.3
ARCHS = armv7 armv7s
INSTALL_TARGET_PROCESSES = A6XReader

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = A6XReader
A6XReader_FILES = A6XReader/main.m A6XReader/A6XAppDelegate.m A6XReader/A6XAnnotationStore.m A6XReader/A6XDocumentListViewController.m A6XReader/A6XPDFPageView.m A6XReader/A6XAnnotationCanvasView.m A6XReader/A6XDrawingOverlayView.m A6XReader/A6XReaderViewController.m
A6XReader_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore
A6XReader_CFLAGS = -fobjc-arc -Wno-deprecated-declarations

include $(THEOS_MAKE_PATH)/application.mk
