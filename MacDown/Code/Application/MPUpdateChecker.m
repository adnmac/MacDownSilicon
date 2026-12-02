//
//  MPUpdateChecker.m
//  MacDown
//
//  MacDownSilicon: checks the GitHub releases of the MacDownSilicon
//  repository instead of the official (Intel-only) Sparkle feed.
//

#import <Cocoa/Cocoa.h>
#import "MPUpdateChecker.h"


static NSString * const kMPReleasesAPIURL =
    @"https://api.github.com/repos/adnmac/MacDownSilicon/releases?per_page=30";
static NSString * const kMPReleasesPageURL =
    @"https://github.com/adnmac/MacDownSilicon/releases";

/** Info.plist key holding this build's release number. */
static NSString * const kMPReleaseNumberInfoKey = @"MDSReleaseNumber";
/** User default: release number the user chose to skip. */
static NSString * const kMPSkippedReleaseKey = @"MDSSkippedReleaseNumber";


@implementation MPUpdateChecker
{
    BOOL _checking;
}

+ (NSInteger)releaseNumberFromTag:(NSString *)tag
{
    NSRegularExpression *re = [NSRegularExpression
        regularExpressionWithPattern:@"silicon[.-](\\d+)"
                             options:NSRegularExpressionCaseInsensitive
                               error:NULL];
    NSTextCheckingResult *match =
        [re firstMatchInString:tag options:0 range:NSMakeRange(0, tag.length)];
    if (!match)
        return 1;
    return [[tag substringWithRange:[match rangeAtIndex:1]] integerValue];
}

+ (NSInteger)currentReleaseNumber
{
    id value = [NSBundle mainBundle].infoDictionary[kMPReleaseNumberInfoKey];
    return [value respondsToSelector:@selector(integerValue)]
        ? [value integerValue] : 0;
}

- (void)checkForUpdatesInteractively:(BOOL)interactive
{
    if (_checking)
        return;
    _checking = YES;

    NSMutableURLRequest *request = [NSMutableURLRequest
        requestWithURL:[NSURL URLWithString:kMPReleasesAPIURL]];
    request.timeoutInterval = 15;
    [request setValue:@"application/vnd.github+json"
   forHTTPHeaderField:@"Accept"];
    [request setValue:@"MacDownSilicon" forHTTPHeaderField:@"User-Agent"];

    NSURLSessionDataTask *task = [[NSURLSession sharedSession]
        dataTaskWithRequest:request
          completionHandler:^(NSData *data, NSURLResponse *response,
                              NSError *error) {
        NSInteger status = [response isKindOfClass:[NSHTTPURLResponse class]]
            ? ((NSHTTPURLResponse *)response).statusCode : 0;
        id json = nil;
        if (!error && status == 200 && data)
            json = [NSJSONSerialization JSONObjectWithData:data options:0
                                                     error:NULL];
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_checking = NO;
            if (![json isKindOfClass:[NSArray class]])
            {
                if (interactive)
                    [self showErrorAlert];
                return;
            }
            [self handleReleases:json interactive:interactive];
        });
    }];
    [task resume];
}


#pragma mark - Private

- (void)handleReleases:(NSArray *)releases interactive:(BOOL)interactive
{
    NSDictionary *newest = nil;
    NSInteger newestNumber = 0;
    for (NSDictionary *release in releases)
    {
        if (![release isKindOfClass:[NSDictionary class]])
            continue;
        if ([release[@"draft"] boolValue])
            continue;
        if ([release[@"prerelease"] boolValue] && !self.includesPreReleases)
            continue;
        NSString *tag = release[@"tag_name"];
        if (![tag isKindOfClass:[NSString class]])
            continue;
        NSInteger number = [MPUpdateChecker releaseNumberFromTag:tag];
        if (number > newestNumber)
        {
            newestNumber = number;
            newest = release;
        }
    }

    NSInteger current = [MPUpdateChecker currentReleaseNumber];
    if (!newest || newestNumber <= current)
    {
        if (interactive)
            [self showUpToDateAlert];
        return;
    }

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if (!interactive
            && [defaults integerForKey:kMPSkippedReleaseKey] >= newestNumber)
        return;

    [self showUpdateAlertForRelease:newest number:newestNumber];
}

- (void)showUpdateAlertForRelease:(NSDictionary *)release
                           number:(NSInteger)number
{
    NSString *name = release[@"name"];
    if (![name isKindOfClass:[NSString class]] || !name.length)
        name = release[@"tag_name"];
    NSString *page = release[@"html_url"];
    if (![page isKindOfClass:[NSString class]])
        page = kMPReleasesPageURL;

    NSAlert *alert = [[NSAlert alloc] init];
    alert.messageText = NSLocalizedString(
        @"A new version of MacDownSilicon is available.",
        @"Update alert title");
    alert.informativeText = [NSString stringWithFormat:NSLocalizedString(
        @"%@ is available on GitHub. Download it, then replace MacDownSilicon "
        @"in your Applications folder.", @"Update alert body"), name];
    [alert addButtonWithTitle:NSLocalizedString(@"Download",
                                                @"Update alert button")];
    [alert addButtonWithTitle:NSLocalizedString(@"Later",
                                                @"Update alert button")];
    [alert addButtonWithTitle:NSLocalizedString(@"Skip This Version",
                                                @"Update alert button")];

    NSModalResponse response = [alert runModal];
    if (response == NSAlertFirstButtonReturn)
    {
        [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:page]];
    }
    else if (response == NSAlertThirdButtonReturn)
    {
        [[NSUserDefaults standardUserDefaults]
            setInteger:number forKey:kMPSkippedReleaseKey];
    }
}

- (void)showUpToDateAlert
{
    NSAlert *alert = [[NSAlert alloc] init];
    alert.messageText = NSLocalizedString(@"You’re up to date!",
                                          @"Update alert title");
    alert.informativeText = NSLocalizedString(
        @"No newer version of MacDownSilicon is available on GitHub.",
        @"Update alert body");
    [alert runModal];
}

- (void)showErrorAlert
{
    NSAlert *alert = [[NSAlert alloc] init];
    alert.messageText = NSLocalizedString(@"Could not check for updates.",
                                          @"Update alert title");
    alert.informativeText = NSLocalizedString(
        @"GitHub could not be reached. Check your connection and try again.",
        @"Update alert body");
    [alert runModal];
}

@end
