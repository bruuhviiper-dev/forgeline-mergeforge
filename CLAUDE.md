# MergeForge — Forgeline App 5

**Package:** com.forgelinelabs.mergeforge
**Accent:** #0D9488 (teal-600)
**Free tier:** 2 merges/day
**IAP:** mergeforge_pro (annual, 7-day trial) · mergeforge_pro_lifetime

## Keystore
- File: `android/app/upload-keystore.jks`
- Alias: `mergeforge-upload`
- Password: `MergeForge2024!Upload`

## Phases
1. **Foundation** ← DONE: Flutter create, theme, billing stub, navigation, onboarding, home stub, paywall, settings
2. **Core PDF ops** — Merge (pdf package), Split, Reorder pages (drag), Remove pages
3. **File management** — Recent files (sqflite), file picker, SAF, share_plus export
4. **Billing live** — PurchaseService real, paywall trial, limit enforcement, notifications
5. **Polish** — accessibility, dark mode, R8 proguard
6. **Release** — icon, AAB signed, delivery package Desktop\MergeForge-Release-v1.0.0

## Gradle fix (proven in SignForge)
Root `android/build.gradle.kts` has `afterEvaluate { compileSdkVersion(36) }` inside first
`subprojects {}` block — fixes file_picker hardcoding compileSdk 34.
App `android/app/build.gradle.kts` sets `compileSdk = 36` explicitly.

## Build commands (PowerShell only)
```powershell
flutter pub get
flutter analyze
flutter build apk --release    # test on device
flutter build appbundle --release  # Play Console
```
