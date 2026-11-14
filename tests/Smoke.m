#import <Cocoa/Cocoa.h>
#import <FinderSync/FinderSync.h>
#import <objc/runtime.h>
#import "FinderSync.h"
static NSURL *destination;
@interface TestController : NSObject
- (NSURL *)targetedURL;
@end
@implementation TestController
- (NSURL *)targetedURL { return destination; }
@end
static id controller(id self, SEL cmd) { return [TestController new]; }
static NSURL *target(id self, SEL cmd) { return destination; }
static void reveal(id self, SEL cmd, NSArray *urls) {}
@interface FinderSync (Testing)
- (void)createNewWordDocument:(id)sender;
- (void)createNewExcelDocument:(id)sender;
- (void)createNewPowerPointDocument:(id)sender;
- (void)createNewTextFile:(id)sender;
@end
int main(int argc, char **argv) { @autoreleasepool {
 destination = [NSURL fileURLWithPath:[NSString stringWithUTF8String:argv[1]]];
 [[NSFileManager defaultManager] createDirectoryAtURL:destination withIntermediateDirectories:YES attributes:nil error:nil];
 method_setImplementation(class_getClassMethod([FIFinderSyncController class], @selector(defaultController)), (IMP)controller);
 method_setImplementation(class_getInstanceMethod([NSWorkspace class], @selector(activateFileViewerSelectingURLs:)), (IMP)reveal);
 FinderSync *sync = [FinderSync alloc];
 for (int i=0;i<2;i++) {
 [sync createNewTextFile:nil];[sync createNewWordDocument:nil];[sync createNewExcelDocument:nil];[sync createNewPowerPointDocument:nil];
 }
 NSArray *files=[[NSFileManager defaultManager] contentsOfDirectoryAtPath:destination.path error:nil];
 NSLog(@"Created %lu files",(unsigned long)files.count);
 return files.count == 8 ? 0 : 1;
}}
