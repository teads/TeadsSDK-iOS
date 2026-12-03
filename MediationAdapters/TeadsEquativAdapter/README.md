# Teads - iOS Equativ Display SDK 8 Mediation Adapter

> Mediation adapter to be used in conjunction with Equativ Display SDK 8 to deliver Teads ads on iOS devices.

This adapter supersedes `TeadsSASAdapter`, which targets the deprecated Smart Display SDK 7.

## Requirements

- ![Platform: iOS 14+](https://img.shields.io/badge/Platform-iOS%2014%2B-blue.svg?style=flat)
- ![Equativ Display SDK: 8.6+](https://img.shields.io/badge/Equativ%20Display%20SDK-8.6+-blue.svg?style=flat)
- ![Teads SDK: 6.3.0+](https://img.shields.io/badge/Teads%20SDK-6.3.0+-blue.svg?style=flat)

## Features

- ✅ Displaying Teads interstitials

## Installation

Before installing the Teads adapter, implement [Equativ Display SDK 8](https://help-display-sdk.equativ.com/ios/) in your application.

> ⚠️ `TeadsEquativAdapter` and `TeadsSASAdapter` cannot be installed in the same target. Both
> Equativ SDK generations vendor a framework named `SASDisplayKit`, so a target that links both
> pods fails to build with a duplicate-module error. Install one or the other.

#### CocoaPods

Add the pod to your `Podfile`:

```ruby
platform :ios, '14.0'
pod 'TeadsEquativAdapter'
```

Then run `pod install --repo-update`.

## Console setup

Create an **In-App Mediation Custom Adapter** insertion in the Equativ console with:

| Field | Value |
|---|---|
| Format Type | Interstitial |
| Adapter Class | `TeadsEquativInterstitialAdapter` |

The **Placement Info** field takes the placement description as JSON. It uses the same keys as
the Teads AdMob adapter:

```json
{
  "articleUrl": "https://example.com/article",
  "widgetId": "YOUR_WIDGET_ID",
  "installationKey": "YOUR_INSTALLATION_KEY",
  "pbf": 2
}
```

`articleUrl`, `widgetId` and `installationKey` are required. `pbf` is an optional bid floor price
in US dollars; decimals are allowed (e.g. `0.01`).

> A v8 Media or interstitial insertion cannot be copied from a v7 one — the payload is the
> Combined SDK placement config, not the v7 format.

## Integration Documentation

Integration instructions are available on the [Teads SDK Documentation](https://sdk.teads.com/docs/ios/Mediation/equativ).
