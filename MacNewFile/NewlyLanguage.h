#import <Foundation/Foundation.h>
#import <pwd.h>
#import <unistd.h>

// Shared read-only configuration for the Finder extension. The host is the only writer.
static inline NSString *NewlyLanguagePath(void) {
    struct passwd *user = getpwuid(getuid());
    NSString *home = user ? [NSString stringWithUTF8String:user->pw_dir] : NSHomeDirectory();
    return [home stringByAppendingPathComponent:@"Library/Application Support/Newly/language.plist"];
}
static inline NSString *NewlyLanguage(void) {
    NSDictionary *settings = [NSDictionary dictionaryWithContentsOfFile:NewlyLanguagePath()];
    NSString *language = settings[@"language"];
    if ([language isEqualToString:@"en"] || [language isEqualToString:@"zh-Hans"]) return language;
    return [[NSLocale preferredLanguages].firstObject hasPrefix:@"zh"] ? @"zh-Hans" : @"en";
}
static inline NSString *NewlyLocalized(NSString *key) {
    NSBundle *root = [NSBundle bundleForClass:NSClassFromString(@"FinderSync") ?: NSClassFromString(@"AppDelegate")];
    NSString *path = [root pathForResource:NewlyLanguage() ofType:@"lproj"];
    NSBundle *localized = path ? [NSBundle bundleWithPath:path] : root;
    return [localized localizedStringForKey:key value:key table:nil];
}
