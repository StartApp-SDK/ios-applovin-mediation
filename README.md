# Start.io AppLovin MAX iOS Adapter

This guide is for publishers who want to serve Start.io (formerly StartApp) ads in their iOS application using AppLovin MAX as the mediation network.

The adapter supports banner, MREC, interstitial, rewarded and native ads.

> This repository also contains a [sample application](ios-applovin-mediation-sample) that works with the adapter.
>
> If you have any questions, [contact us](https://support.start.io/hc/en-us/requests/new).

## Requirements

- iOS 13.0+
- AppLovin MAX SDK 13.0.0+
- Start.io SDK 5.0.0+

Swift Package Manager resolves both SDKs automatically as dependencies of the adapter.

## 1. Prerequisites

### AppLovin is set as your mediation network

This guide assumes you are already familiar with AppLovin mediation and have integrated the AppLovin MAX iOS SDK into your application with at least one Ad Unit. Otherwise, please start with the AppLovin documentation:

- [AppLovin MAX mediation](https://dash.applovin.com/documentation/mediation)
- [AppLovin MAX iOS integration](https://dash.applovin.com/documentation/mediation/ios/getting-started/integration)

### Your application is defined in your Start.io account

1. Log in to your [Start.io publisher's account](https://portal.start.io/#/signin).
1. [Add your application](https://support.start.io/hc/en-us/articles/202766743) and get its App ID.

   <img src="docs/images/startio-app-id.png" alt="App ID in the Start.io portal" width="700">

## 2. Integrate the adapter

The adapter is distributed via Swift Package Manager.

### Xcode

1. Select **File > Add Package Dependencies...**
1. Enter the repository URL:
   ```
   https://github.com/StartApp-SDK/ios-applovin-mediation.git
   ```
1. Set **Dependency Rule** to **Up to Next Major Version** starting from `3.0.1`.
1. Add the `StartioApplovinMediation` library to your application target.

### Package.swift

Add the package to your dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/StartApp-SDK/ios-applovin-mediation.git", .upToNextMajor(from: "3.0.1"))
]
```

Then add the product to your target:

```swift
.target(
    name: "YourTarget",
    dependencies: [
        .product(name: "StartioApplovinMediation", package: "ios-applovin-mediation")
    ]
)
```

## 3. Configure your mediation settings

1. Log in to your [AppLovin account](https://dash.applovin.com/).
1. In the left menu, go to **MAX > Mediation > Networks**.

   <img src="docs/images/max-networks-menu.png" alt="Networks item in the MAX menu" width="220">
1. Scroll down and select **Click here to add a Custom Network**.

   <img src="docs/images/max-add-custom-network.png" alt="Link for adding a custom network" width="700">
1. On the **Manage Network** page, fill in the following fields:

   | Field | Value |
   | --- | --- |
   | Network Type | `SDK` |
   | Custom Network Name | `Start.io` |
   | iOS Adapter Class Name | `StartioAppLovinAdapter` |

1. Click **Save**.

   <img src="docs/images/max-manage-network.png" alt="Completed Manage Network page" width="700">

## 4. Set up your Ad Units

1. Go to **MAX > Mediation > Manage > Ad Units** and create or open an Ad Unit.
1. In the Ad Unit waterfall, find **Custom Network (SDK) - Start.io** under **Custom Networks & Deals** and expand it.
1. Set **Status** to enabled.
1. Set **App ID** to your Start.io App ID.
1. Set **Placement ID** to your Start.io ad unit ID.
1. Set **CPM Price**, and pass the same value as `minCPM` in the custom parameters, for example `{"minCPM":7.5}`.

   <img src="docs/images/max-ad-unit-settings.png" alt="Start.io custom network settings in an Ad Unit" width="700">

> [!IMPORTANT]
> - The Start.io App ID is mandatory. The adapter does not work without it.
> - Use the same App ID for all Ad Units of the same application.

### Custom parameters

Custom parameters are passed in JSON format.

| Name | Ad formats | Values | Description | Example |
| --- | --- | --- | --- | --- |
| `minCPM` | All | Any non-negative number | Filters out ads with a CPM below this value. Set it for every Ad Unit, equal to its CPM price | `{"minCPM":7.5}` |
| `adTag` | All | Any string | Start.io ad unit ID or any meaningful tag. Ignored if **Placement ID** is set | `{"adTag":"BannerAdTag"}` |
| `interstitialMode` | Interstitial | `VIDEO` | Requests video interstitials only | `{"interstitialMode":"VIDEO"}` |
| `nativeImageSize` | Native | `<width>x<height>` | Main image size | `{"nativeImageSize":"1200x628"}` |
| `nativeSecondaryImageSize` | Native | `<width>x<height>` | Secondary image (icon) size | `{"nativeSecondaryImageSize":"150x150"}` |

To pass several parameters, combine them in one JSON object:

```json
{"minCPM":7.5, "nativeImageSize":"1200x628", "nativeSecondaryImageSize":"150x150"}
```

## Need help?

- Take a look at the [sample application](ios-applovin-mediation-sample).
- Read the [online version of this guide](https://support.start.io/hc/en-us/articles/4543205763986-AppLovin-MAX-iOS-Adapter).
- [Contact Start.io support](https://support.start.io/hc/en-us/requests/new).
