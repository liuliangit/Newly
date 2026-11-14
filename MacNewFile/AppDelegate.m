//
//  AppDelegate.m
//  MacNewFile
//
//  Created by Louie Yin on 2026-01-25.
//

#import "AppDelegate.h"
#import <ServiceManagement/ServiceManagement.h>
#import "NewlyLanguage.h"
#import "NewlyIcons.h"

@interface AppDelegate ()
@property (strong) NSStatusItem *statusItem;

@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    // Enable the Finder extension
    [self setExtensionEnabled:YES];

    // Create menu bar icon
    self.statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSSquareStatusItemLength];

    NSImage *icon = NewlyBrandStatusIcon();
    if (icon) {
        icon.size = NSMakeSize(18, 18);
        icon.template = YES;
        self.statusItem.button.image = icon;
    } else {
        self.statusItem.button.title = NSLocalizedString(@"NF", nil);  // Fallback to text
    }

    [self rebuildMenu];

    // Migrate older installations away from a permanently running menu-bar host.
    // The Finder extension remains enabled and is managed independently by macOS.
    if (@available(macOS 13.0, *)) {
        SMAppService *service = [SMAppService mainAppService];
        if (service.status == SMAppServiceStatusEnabled || service.status == SMAppServiceStatusRequiresApproval) {
            NSError *error = nil;
            [service unregisterAndReturnError:&error];
            if (error) NSLog(@"Failed to remove legacy login item: %@", error);
        }
    }
}


- (void)rebuildMenu {
    NSMenu *menu = [[NSMenu alloc] init];
    [menu addItemWithTitle:NewlyLocalized(@"Newly is running") action:nil keyEquivalent:@""];
    NSMenuItem *languageItem = [[NSMenuItem alloc] initWithTitle:NewlyLocalized(@"Language") action:nil keyEquivalent:@""];
    NSMenu *languages = [[NSMenu alloc] init];
    for (NSString *code in @[@"zh-Hans", @"en"]) {
        NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:[code isEqualToString:@"en"] ? @"English" : @"简体中文"
                                                                   action:@selector(changeLanguage:) keyEquivalent:@""];
        item.target = self;
        item.representedObject = code;
        item.state = [NewlyLanguage() isEqualToString:code] ? NSControlStateValueOn : NSControlStateValueOff;
        [languages addItem:item];
    }
    languageItem.submenu = languages;
    [menu addItem:languageItem];
    [menu addItem:[NSMenuItem separatorItem]];
    [menu addItemWithTitle:NewlyLocalized(@"Quit") action:@selector(terminate:) keyEquivalent:@"q"];
    self.statusItem.menu = menu;
    self.statusItem.button.toolTip = @"Newly";
}

- (void)changeLanguage:(NSMenuItem *)sender {
    NSString *path = NewlyLanguagePath();
    NSError *error = nil;
    [[NSFileManager defaultManager] createDirectoryAtPath:path.stringByDeletingLastPathComponent
                            withIntermediateDirectories:YES attributes:nil error:&error];
    if (error || ![@{@"language": sender.representedObject} writeToFile:path atomically:YES]) {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = NewlyLocalized(@"Unable to save language");
        [alert runModal];
        return;
    }
    [self rebuildMenu];
    // Finder reads the preference on each menu opening, with no Finder restart.
}

- (void)setExtensionEnabled:(BOOL)enabled {
    NSTask *task = [[NSTask alloc] init];
    task.launchPath = @"/usr/bin/pluginkit";
    task.arguments = @[
        @"-e",
        enabled ? @"use" : @"ignore",
        @"-i",
        @"com.louieyin.MacNewFile.MacNewFileFinderExtension"
    ];
    [task launch];
    [task waitUntilExit];
}

- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app {
    return YES;
}

@end
