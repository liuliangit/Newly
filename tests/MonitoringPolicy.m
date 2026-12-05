#import <Cocoa/Cocoa.h>
#import <FinderSync/FinderSync.h>
#import <objc/runtime.h>
#import "FinderSync.h"

@interface FinderSync (MonitoringTest)
- (void)updateDirectoryURLs;
@end
@interface RecordingController : NSObject
@property(nonatomic,copy) NSSet<NSURL *> *directoryURLs;
@property(nonatomic) NSInteger writes;
@end
@implementation RecordingController
- (void)setDirectoryURLs:(NSSet<NSURL *> *)urls { _directoryURLs=[urls copy]; _writes++; }
@end
static RecordingController *recording;
static id controller(id self, SEL cmd) { return recording; }
int main(void) { @autoreleasepool {
 recording=[RecordingController new];
 method_setImplementation(class_getClassMethod(FIFinderSyncController.class,@selector(defaultController)),(IMP)controller);
 FinderSync *extension=[FinderSync alloc];
 [extension updateDirectoryURLs];
 NSCAssert(recording.directoryURLs.count==1,@"Must not claim mounted volumes as roots");
 NSCAssert([recording.directoryURLs.anyObject.path isEqualToString:@"/"],@"Local filesystem must remain monitored");
 [extension updateDirectoryURLs];
 NSCAssert(recording.writes==1,@"Do not re-register unchanged roots");
 NSLog(@"PASS: actual updateDirectoryURLs excludes mounted roots and avoids repeated registration");
}}
