# Changelog — MicroG-RE-Matepad-T10

Summary of changes applied on top of `MorpheApp/MicroG-RE` for older Huawei devices (2 GB RAM, no HMS):

## 1. Default Device Profile (Pixel XL — Android 10)
- Added `play-services-core/src/main/res/xml/profile_marlin_29.xml` for **Google Pixel XL (`marlin`, Android 10 / SDK 29)**.
- Updated the default profile in `play-services-base/core/src/main/kotlin/org/microg/gms/settings/SettingsProvider.kt` (`queryProfile`) from `"auto"` to `"marlin_29"`.

## 2. Privacy Defaults
- Updated `SettingsProvider.kt` (`queryAuth`) and `play-services-core/src/main/res/xml/preferences_privacy.xml`:
  - Enabled by default (`true`): `TRUST_GOOGLE`, `VISIBLE`, `INCLUDE_ANDROID_ID`, `STRIP_DEVICE_NAME`.
  - Disabled by default (`false`): `TWO_STEP_VERIFICATION` and `FIND_DEVICES`.

## 3. Maps Optimization (No HMS)
- Made `:play-services-maps:core:hms` optional and disabled by default via `hasModule("maps_hms", false)` in `settings.gradle` and `play-services-core/build.gradle`, keeping **Mapbox/MapLibre** and **VTM** to reduce APK size and RAM usage.

## 4. Standard GMS (`com.google.android.gms`) & Companion Signature Fix
- Set `basePackageName = "com.google"` in `build.gradle` so the main APK builds as `com.google.android.gms` for full native app & notification support on Huawei devices (ReVanced/Morphe apps are patched directly via ReVanced, no `:gms-proxy` module needed).
- Added `<meta-data android:name="${basePackageName}.android.gms.SPOOFED_PACKAGE_SIGNATURE" android:value="38918a453d07199354f8b19af05ec6562ced5788" />` to `vending-app/src/main/AndroidManifest.xml` and `VENDING_PACKAGE_NAME` signature spoofing in `PackageUtils.firstSignatureDigest` so **"MicroG Companion/Play Store has correct signature"** passes on Huawei devices without ROM-level signature spoofing.

## 5. Huawei Target SDK, Vending Version & Licensing Fix
- Set `androidTargetSdk = 29` (Android 10 / EMUI 10.1) and `ourVendingVersionCode = 84022600` (`0.3.10.40226`) in `build.gradle` to match upstream `microg/GmsCore`.
- Fixed `CHECKIN_SETTINGS_PROVIDER` URI in `vending-app/src/main/java/com/android/vending/licensing/LicensingService.kt` (`content://com.google.android.gms.microg.settings/check-in`) and removed the `CHECK_LICENSE` manifest permission gate on `LicensingService` so Pairip / Play Licensing works for pre-installed apps.
- Verified build with `./gradlew :play-services-core:assembleHuaweiDebug :vending-app:assembleHuaweiDebug`:
  - `com.google.android.gms-255070317-hw.apk`
  - `com.android.vending-84022600-hw.apk` (`com.android.vending`)

## 6. Update to Morphe MicroG 8.0.1 & Automatic Update Checks (`v8.0.1-matepad.1`)
- Merged `MorpheApp/morphe-microg` **8.0.1** (`e4099319`) while preserving `basePackageName = "com.google"`, `androidTargetSdk = 29`, `ourVendingVersionCode = 84022600` (`0.3.10.40226`), `marlin_29` profile, privacy defaults, Companion signature spoofing, Pairip/Licensing fix, `:persistent` Huawei `SignatureService`, disabled optional modules, R8 minification, and disabled cell location learning.
- Set `ourGmsVersionCode = 255070354` and `ourGmsVersionName = "8.0.1-matepad.1"`.
- Re-enabled and adapted the in-app updater (`AppUpdater.kt`, `UpdateCheckScheduler.kt`, `MainSettingsActivity.java`) to check `opydigital/MicroG-RE-Matepad-T10`'s `microg-release.json` (with GitHub Releases API fallback), parse `-matepad.<N>` and `-hw`/`-user` version strings, and pick only GMS APKs matching the installed flavor/ABI.
- Updated `.github/scripts/publish-release-json.sh` and added GitHub Actions workflows:
  - `.github/workflows/update-release-json.yml`: automatically syncs `microg-release.json` on `main` when a release is published or edited.
  - `.github/workflows/check-upstream-updates.yml`: checks `MorpheApp/morphe-microg` daily for newer stable releases and opens a GitHub Issue.
- Build command: `./gradlew :play-services-core:assembleHuaweiRelease -Pabi=arm64-v8a :vending-app:assembleHuaweiRelease`
  - `com.google.android.gms-255070354-hw.apk`
  - `com.android.vending-84022600-hw.apk`

## 7. Update to Morphe MicroG 8.0.2 (`v8.0.2-matepad.1`)
- Merged `MorpheApp/morphe-microg` **8.0.2** (`f90d6975`) with `ourGmsVersionCode = 255070366` and `ourGmsVersionName = "8.0.2-matepad.1"`, preserving all MatePad T10s / Huawei customizations (`com.google.android.gms`, `targetSdkVersion = 29`, `ourVendingVersionCode = 84022600`, R8 minification, `arm64-v8a`, `:persistent` SignatureService, disabled optional modules, auto-updater).
- Includes upstream 8.0.2 features and fixes: `MdiSyncService`, `GoogleAuthAangService`, `MobStoreFileService`, `InAppReachService`, variable fonts, Family Link auth fix, FIDO passkey QR crash fix, Phenotype fixes, and GCM reconnect/foreground improvements.
- Fixed `back_merge.yml` to skip cleanly when no `dev` branch exists.
- **`v8.0.2-matepad.2` (`255070367`):** Fixed R8 crash in `ChimeGmsRegistrationHelper` (`failed to create gRPC class for interface ...`) by adding Wire `Service`, `Grpc*Client`, and `WireEnum` keep rules in `proguard.flags`.
