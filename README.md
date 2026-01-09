# Prevently

An iOS app for daily prayer and reflection, built with SwiftUI and CloudKit.

## Requirements

- **Xcode 15.0+**
- **iOS 16.0+** target
- **Apple Developer Account** (required for CloudKit and Sign in with Apple)

## Quick Start

### Option 1: Using XcodeGen (Recommended)

1. **Install XcodeGen** (if not already installed):
   ```bash
   brew install xcodegen
   ```

2. **Generate the Xcode project**:
   ```bash
   cd /Users/apollo/Coding/Prevently
   xcodegen generate
   ```

3. **Open in Xcode**:
   ```bash
   open Prevently.xcodeproj
   ```

4. **Configure your development team** in Signing & Capabilities

5. **Run** on Simulator or device (⌘ + R)

### Option 2: Manual Xcode Project

1. Open Xcode → File → New → Project → iOS App
2. Name: `Prevently`, Interface: `SwiftUI`, Language: `Swift`
3. Delete the generated files and drag in the `Prevently/` folder
4. Enable capabilities: **Sign in with Apple** + **CloudKit**
5. Set deployment target to iOS 16.0

## Project Structure

```
Prevently/
├── App/                    # App entry point and configuration
│   ├── PreventlyApp.swift
│   └── AppConfiguration.swift
├── Models/                 # Data models
│   ├── User.swift
│   └── SubscriptionTier.swift
├── Views/                  # SwiftUI views
│   ├── ContentView.swift
│   └── Authentication/
│       ├── LoginView.swift
│       └── SignUpView.swift
├── Services/               # Business logic
│   └── AuthenticationService.swift
├── Utilities/              # Helpers
│   └── Environment.swift
└── Resources/
    ├── Assets.xcassets/
    ├── Configuration/
    │   ├── Local.xcconfig
    │   └── Production.xcconfig
    └── Info.plist
```

## Environment Configuration

| Environment | Bundle ID | CloudKit Container |
|-------------|-----------|-------------------|
| Debug (Local) | `com.prevently.dev` | `iCloud.com.prevently.dev` |
| Release (Prod) | `com.prevently` | `iCloud.com.prevently` |

### Build Schemes

- **Prevently-Local**: Debug builds with local API and dev CloudKit container
- **Prevently-Production**: Release builds with production settings

## Subscription Tiers

| Feature | Free | Premium |
|---------|:----:|:-------:|
| Daily readings | ✓ | ✓ |
| Basic prayers | ✓ | ✓ |
| Liturgical calendar | ✓ | ✓ |
| Offline access | | ✓ |
| Audio readings | | ✓ |
| Prayer journal | | ✓ |
| Ad-free experience | | ✓ |
| Historical archive | | ✓ |

## Apple Developer Setup

Before running on a device, you need:

1. **Apple Developer Account** enrolled in the Apple Developer Program
2. **App ID** with Sign in with Apple and CloudKit capabilities
3. **CloudKit Container** created in the CloudKit Dashboard
4. **Provisioning Profile** with the required entitlements

## License

[Your License Here]
