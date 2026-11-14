#import <Cocoa/Cocoa.h>
#import "AppDelegate.h"
#import "FinderSync.h"
#import "NewlyLanguage.h"
#import "NewlyIcons.h"
@interface AppDelegate (Test)
- (void)changeLanguage:(NSMenuItem *)sender;
@end
int main(void) { @autoreleasepool {
 [NSApplication sharedApplication];
 NSString *path=NewlyLanguagePath();
 NSData *original=[NSData dataWithContentsOfFile:path];
 AppDelegate *host=[AppDelegate new];
 FinderSync *extension=[FinderSync alloc];
 for (NSString *language in @[@"en", @"zh-Hans"]) {
  NSMenuItem *sender=[NSMenuItem new];sender.representedObject=language;
  [host changeLanguage:sender];
  NSCAssert([NewlyLanguage() isEqualToString:language], @"Persisted language mismatch");
  NSMenu *menu=[extension menuForMenuKind:FIMenuKindContextualMenuForContainer];
  NSCAssert(menu.numberOfItems==3, @"Root menu mismatch");
  NSCAssert([menu itemAtIndex:2].submenu.numberOfItems==5, @"Apple apps must not be present");
  NSString *expected=[language isEqualToString:@"en"] ? @"New File" : @"新建文件";
  NSCAssert([[menu itemAtIndex:2].title isEqualToString:expected], @"Finder language mismatch");
  for (NSMenuItem *item in [menu itemAtIndex:2].submenu.itemArray) {
   NSCAssert(item.image && !item.image.isTemplate, @"Missing explicitly tinted menu icon");
   NSCAssert(NSEqualSizes(item.image.size, NSMakeSize(16,16)), @"Inconsistent icon size");
  }
  NSCAssert(NewlySystemIcon(@"doc.badge.plus") != nil, @"Missing status icon");
  NSLog(@"PASS %@: %@, %@, %@",language,[menu itemAtIndex:0].title,[menu itemAtIndex:1].title,[menu itemAtIndex:2].title);
 }
 if(original) [original writeToFile:path atomically:YES];
 else [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
 return 0;
}}
