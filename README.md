# Daily Check-In — Haven Checklist App
## Developer Handoff Document

---

## What This Is

A SwiftUI iPhone/iPad app for kids to complete a daily checklist before screen time is unlocked. Each kid has their own profile and checklist. Parents access settings via a PIN.

---

## Project Structure

```
HavenChecklist/
├── HavenChecklistApp.swift       ← App entry point
├── Models/
│   ├── Models.swift              ← All data models (KidProfile, ChecklistItem, etc.)
│   └── ColorExtension.swift      ← Hex color support
├── ViewModels/
│   └── FamilyStore.swift         ← Main data store (ObservableObject, persistence, daily reset)
├── Views/
│   ├── RootView.swift            ← Entry view, switches between onboarding and main app
│   ├── WelcomeView.swift         ← First-launch onboarding screen
│   ├── MainTabView.swift         ← Tab bar: one tab per kid + Settings
│   ├── KidChecklistView.swift    ← Main checklist screen per kid
│   ├── SettingsGateView.swift    ← PIN entry guard for settings
│   ├── SettingsView.swift        ← Parent settings panel
│   ├── AddKidView.swift          ← Add/Edit kid profile sheets
│   └── ChangePINView.swift       ← Change PIN flow
├── Components/
│   ├── CheckRowView.swift        ← Reusable checklist row
│   └── AppTheme.swift            ← Design tokens (colors, fonts)
```

---

## Setup Instructions

### 1. Create the Xcode Project

1. Open Xcode → **File > New > Project**
2. Choose **App** (iOS)
3. Product Name: `HavenChecklist`
4. Bundle Identifier: `com.yourname.havenchecklist` (change to your Apple Developer team ID)
5. Interface: **SwiftUI**
6. Language: **Swift**
7. Minimum Deployment: **iOS 16.0**

### 2. Add the Source Files

Copy all `.swift` files from this handoff into the Xcode project, preserving the folder structure. In Xcode, **drag folders** into the Project Navigator and choose **"Create groups"**.

### 3. Add Custom Fonts (Optional but recommended)

The app uses **Baloo 2** (ExtraBold) and **Nunito** (Regular, SemiBold, Bold). Both are free from Google Fonts: https://fonts.google.com

To add them:
1. Download the `.ttf` files
2. Drag them into Xcode under `Resources/Fonts/`
3. In `Info.plist`, add the key **Fonts provided by application** (array) with each font filename, e.g.:
   - `Baloo2-ExtraBold.ttf`
   - `Nunito-Regular.ttf`
   - `Nunito-SemiBold.ttf`
   - `Nunito-Bold.ttf`

> If fonts are not added, the app falls back to SF Rounded automatically. Everything will still work and look good.

### 4. App Icon

Add an app icon to `Assets.xcassets > AppIcon`. A simple 🌅 emoji on a warm cream (#FDF6EC) background works great and matches the brand.

### 5. Capabilities

No special entitlements needed. The app uses only:
- `UserDefaults` for persistence (no iCloud sync required)
- No network access
- No camera/photo access

### 6. Run & Test

- Build on a real iPhone for best feel
- Test iPad layout — SwiftUI adapts automatically
- Default parent PIN is `1234` — change it in the app after first launch

---

## Key Design Decisions

| Decision | Reason |
|---|---|
| `UserDefaults` for persistence | Simple, no server needed, works offline forever |
| Daily reset via `lastResetDate` comparison | Survives app restarts and device reboots |
| PIN stored in UserDefaults | Parent-facing, not sensitive financial data |
| `@EnvironmentObject` for `FamilyStore` | Clean state sharing across all views |
| Tab-per-kid navigation | Instant switching, no friction for kids |

---

## Customisation Notes for Client

These are easy to change without deep Swift knowledge:

- **Checklist items**: Edit `KidProfile.defaultSections()` in `Models.swift`
- **Colors**: Edit `AppTheme.swift`  
- **Default PIN**: Change `AppConstants.defaultPIN` in `Models.swift` (default is `"1234"`)
- **Avatar/color options**: Edit `AppConstants.avatarOptions` and `AppConstants.colorOptions` in `Models.swift`

---

## App Store Submission Checklist

- [ ] Apple Developer Program account ($99/year at developer.apple.com)
- [ ] Bundle ID registered in App Store Connect
- [ ] App icon (1024×1024 PNG, no alpha)
- [ ] At least 3 screenshots per device size
- [ ] Privacy policy URL (even for no-data apps, Apple requires one — a simple page saying "this app collects no data" is fine)
- [ ] Age rating: 4+ (appropriate for kids)
- [ ] Category suggestion: **Education** or **Lifestyle**

---

## Contact / Questions

This code was generated as a complete handoff-ready project. A mid-level iOS developer should be able to open, build, and submit this within a few hours.

Estimated App Store review time: 1–3 business days.
