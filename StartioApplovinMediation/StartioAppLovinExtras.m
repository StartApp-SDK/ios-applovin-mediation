/**
 * Copyright 2021 Start.io Inc
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#import "StartioAppLovinExtras.h"
@import StartApp;
@import AppLovinSDK;

NSString *const StartioAppLovinAdapterVersion = @"3.0.1";

static NSString* const StartioAppLovinMediationName = @"max";

static NSString* const StartioAppLovinInterstitialModeKey = @"interstitialMode";
static NSString* const StartioAppLovinAdTagKey = @"adTag";
static NSString* const StartioAppLovinMinCPMKey = @"minCPM";
static NSString* const StartioAppLovinMuteVideoKey = @"muteVideo";
static NSString* const StartioAppLovinNativeImageSizeKey = @"nativeImageSize";
static NSString* const StartioAppLovinNativeSecondaryImageSizeKey = @"nativeSecondaryImageSize";

// legacy values keep the sizes the SDK sent for the matching STANativeAdBitmapSize
static CGSize legacyImageSizeFromString(NSString *format) {
    if ([format isEqualToString:@"SIZE72X72"]) {
        return CGSizeMake(72, 72);
    } else if ([format isEqualToString:@"SIZE100X100"]) {
        return CGSizeMake(100, 100);
    } else if ([format isEqualToString:@"SIZE150X150"]) {
        return CGSizeMake(150, 150);
    } else if ([format isEqualToString:@"SIZE340X340"]) {
        return CGSizeMake(340, 340);
    } else if ([format isEqualToString:@"SIZE1200X628"]) {
        return CGSizeMake(1198, 627);
    }
    return CGSizeZero;
}

static BOOL scanImageDimension(NSString *component, double *dimension) {
    NSScanner *scanner = [NSScanner scannerWithString:component];
    return [scanner scanDouble:dimension] && scanner.isAtEnd && isfinite(*dimension) && *dimension > 0;
}

// "WxH" (e.g. "1200x627") or a legacy "SIZE150X150" value; CGSizeZero when the value is not a valid size
static CGSize imageSizeFromString(id value) {
    if (![value isKindOfClass:NSString.class]) {
        return CGSizeZero;
    }
    NSString *format = [(NSString *)value stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    CGSize legacySize = legacyImageSizeFromString(format);
    if (legacySize.width > 0 && legacySize.height > 0) {
        return legacySize;
    }
    NSArray<NSString *> *components = [format.lowercaseString componentsSeparatedByString:@"x"];
    double width = 0;
    double height = 0;
    if (components.count == 2 && scanImageDimension(components[0], &width) && scanImageDimension(components[1], &height)) {
        return CGSizeMake(width, height);
    }
    return CGSizeZero;
}

static id typedValueForKey(NSDictionary *params, NSString *key, Class expectedClass) {
    id value = params[key] ?: params[key.lowercaseString];
    return [value isKindOfClass:expectedClass] ? value : nil;
}

@implementation StartioAppLovinExtras

- (instancetype)initWithAdapterResponseParameters:(nullable id<MAAdapterResponseParameters>)parameters {
    if (self = [super init]) {
        _prefs = [[STANativeAdPreferences alloc] init];
        _prefs.adsNumber = 1;
        _prefs.autoBitmapDownload = NO;
        _prefs.mediationAdapterInfo = [[STAMediationAdapterInfo alloc] initWithName:StartioAppLovinMediationName
                                                                     adapterVersion:StartioAppLovinAdapterVersion
                                                                mediationSdkVersion:[ALSdk version]];
        
        [self parseParams:parameters.customParameters];
        
        NSString *placementId = [parameters.thirdPartyAdPlacementIdentifier stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        if (placementId.length > 0) {
            _prefs.adTag = placementId;
        }
    }
    return self;
}

- (void)parseParams:(nullable NSDictionary *)params {
    if (params == nil) {
        return;
    }
    
    self.video = [typedValueForKey(params, StartioAppLovinInterstitialModeKey, NSString.class) isEqualToString:@"VIDEO"];
    
    self.prefs.adTag = typedValueForKey(params, StartioAppLovinAdTagKey, NSString.class);
    
    self.prefs.minCPM = [(typedValueForKey(params, StartioAppLovinMinCPMKey, NSString.class) ?: typedValueForKey(params, StartioAppLovinMinCPMKey, NSNumber.class)) doubleValue];
    
    self.prefs.mainImageSize = imageSizeFromString(typedValueForKey(params, StartioAppLovinNativeImageSizeKey, NSString.class));
    
    self.prefs.iconSize = imageSizeFromString(typedValueForKey(params, StartioAppLovinNativeSecondaryImageSizeKey, NSString.class));
}

@end
