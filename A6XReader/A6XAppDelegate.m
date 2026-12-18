// lang: objc ? file: ios/A6XReader/A6XReader/A6XAppDelegate.m ? alvo: iPad4 iOS 10.3.x armv7
#import "A6XAppDelegate.h"
#import "A6XDocumentListViewController.h"

@implementation A6XAppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    A6XDocumentListViewController *list = [[A6XDocumentListViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:list];
    self.window.rootViewController = nav;
    [self.window makeKeyAndVisible];
    return YES;
}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(NSString *)sourceApplication annotation:(id)annotation {
    return [self importURL:url];
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    return [self importURL:url];
}

- (BOOL)importURL:(NSURL *)url {
    if (!url || ![url isFileURL]) return NO;
    NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    NSString *name = [url lastPathComponent];
    if (!name.length) name = @"importado.pdf";
    NSString *dst = [docs stringByAppendingPathComponent:name];
    NSFileManager *fm = [NSFileManager defaultManager];
    if ([fm fileExistsAtPath:dst]) {
        NSString *base = [name stringByDeletingPathExtension];
        NSString *ext = [name pathExtension] ?: @"pdf";
        name = [NSString stringWithFormat:@"%@-%d.%@", base, (int)[[NSDate date] timeIntervalSince1970], ext];
        dst = [docs stringByAppendingPathComponent:name];
    }
    NSError *err = nil;
    if ([url startAccessingSecurityScopedResource]) {
        [fm copyItemAtURL:url toURL:[NSURL fileURLWithPath:dst] error:&err];
        [url stopAccessingSecurityScopedResource];
    } else {
        [fm copyItemAtURL:url toURL:[NSURL fileURLWithPath:dst] error:&err];
    }
    [[NSNotificationCenter defaultCenter] postNotificationName:@"A6XDocumentsChanged" object:nil];
    return err == nil;
}
@end
