//
//  MPUpdateChecker.h
//  MacDown
//
//  MacDownSilicon: checks the GitHub releases of the MacDownSilicon
//  repository instead of the official (Intel-only) Sparkle feed.
//

#import <Foundation/Foundation.h>

@interface MPUpdateChecker : NSObject

/** Whether pre-releases count as available updates. */
@property (nonatomic, assign) BOOL includesPreReleases;

/**
 * Asks GitHub for the newest release.
 *
 * @param interactive NO for the silent check at launch: nothing is shown
 *        unless an update is available and the user has not skipped it.
 *        YES for the menu command: "up to date" and errors are reported too.
 */
- (void)checkForUpdatesInteractively:(BOOL)interactive;

/**
 * Release number of a tag: N in "...-silicon.N" or "...-silicon-N";
 * any other tag (the first release, "v0.8.0d32-arm64") counts as 1.
 */
+ (NSInteger)releaseNumberFromTag:(NSString *)tag;

@end
