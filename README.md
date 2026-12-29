# MicroG-RE-Matepad-T10

A fork of [MorpheApp/morphe-microg](https://github.com/MorpheApp/morphe-microg) (formerly `MorpheApp/MicroG-RE`) optimized for **Huawei devices with 2 GB of RAM** and partial or missing Google Mobile Services (GMS) support, compiled as **standard GMS (`com.google.android.gms`)** for native apps and notifications (with ReVanced/Morphe apps patched directly via ReVanced/Morphe).

> **Base upstream:** `MorpheApp/morphe-microg` **8.0.1** (fork release `v8.0.1-matepad.1`)
> **Current test device:** Huawei MatePad T10s (Latin America version, EMUI 10.1 / `arm64-v8a`)

---

## Key Changes in This Fork

1. **Standard GMS Package (`com.google.android.gms`):**
   - Configured `basePackageName = "com.google"` in [build.gradle](build.gradle) so native apps, push notifications, and system integrations work directly without a proxy APK.
2. **MicroG Companion / Play Store Signature & Pairip/Licensing Fix (Huawei / No ROM Spoofing):**
   - Added `SPOOFED_PACKAGE_SIGNATURE` meta-data to [vending-app/src/main/AndroidManifest.xml](vending-app/src/main/AndroidManifest.xml) and `VENDING_PACKAGE_NAME` handling in [PackageUtils.java](play-services-base/core/src/main/java/org/microg/gms/common/PackageUtils.java) so **"MicroG Companion/Play Store has correct signature"** passes without ROM-level signature spoofing.
   - Aligned `androidTargetSdk = 29` (Android 10 / EMUI 10.1) and `ourVendingVersionCode = 84022600` (`0.3.10.40226`) in [build.gradle](build.gradle), fixed `CHECKIN_SETTINGS_PROVIDER` in [LicensingService.kt](vending-app/src/main/java/com/android/vending/licensing/LicensingService.kt), and removed the `CHECK_LICENSE` gate on `LicensingService`.
3. **2 GB RAM & APK Size Optimizations:**
   - Merged Huawei `SignatureService` into `:persistent` process in [fake-signature/src/huawei/AndroidManifest.xml](fake-signature/src/huawei/AndroidManifest.xml) (~73 MB RAM saved).
   - Disabled unused GMS modules by default (`cast`, `fitness`, `nearby`, `panorama`, `pay`, `tapandpay`, `threadnetwork`, `wearable`, `maps_hms`) via `hasModule(..., false)` in [play-services-core/build.gradle](play-services-core/build.gradle) and [settings.gradle](settings.gradle), keeping **Mapbox/MapLibre** and **VTM**.
   - Enabled R8 minification & resource shrinking for release builds with `arm64-v8a` ABI splits.
   - Disabled cell location learning by default in [SettingsProvider.kt](play-services-base/core/src/main/kotlin/org/microg/gms/settings/SettingsProvider.kt) for Wi-Fi tablets.
4. **Default Pixel XL Profile (Android 10) & Privacy Defaults:**
   - Added [profile_marlin_29.xml](play-services-core/src/main/res/xml/profile_marlin_29.xml) (`marlin`, SDK 29) and set it as the default profile in [SettingsProvider.kt](play-services-base/core/src/main/kotlin/org/microg/gms/settings/SettingsProvider.kt).
   - Enabled privacy toggles by default (`TRUST_GOOGLE`, `VISIBLE`, `INCLUDE_ANDROID_ID`, `STRIP_DEVICE_NAME`), keeping `TWO_STEP_VERIFICATION` and `FIND_DEVICES` disabled.
5. **Automatic Update Checks for This Fork:**
   - **In-app updater ([AppUpdater.kt](play-services-core/src/main/kotlin/org/microg/gms/ui/updater/AppUpdater.kt)):** Re-enabled with daily background checks pointing to `opydigital/MicroG-RE-Matepad-T10`'s [microg-release.json](microg-release.json) (with GitHub Releases API fallback), `-matepad.<N>` / `-hw` version comparison, and GMS-only `-hw` asset selection.
   - **Release metadata sync ([update-release-json.yml](.github/workflows/update-release-json.yml)):** Automatically updates `microg-release.json` on `main` whenever a stable GitHub Release is published or edited.
   - **Upstream update checker ([check-upstream-updates.yml](.github/workflows/check-upstream-updates.yml)):** Daily GitHub Actions job that checks `MorpheApp/morphe-microg` for newer stable releases and opens a GitHub Issue if one is available.

---

## Build Artifacts

- `com.google.android.gms-255070354-hw.apk` — Main MicroG (`play-services-core`, `huawei` release, `arm64-v8a`, R8 minified)
- `com.android.vending-84022600-hw.apk` — MicroG Companion (`vending-app`, `huawei` release)

For detailed modification notes, see [CHANGELOG_CUSTOM.md](CHANGELOG_CUSTOM.md).

---

## Local Build

```bash
./gradlew :play-services-core:assembleHuaweiRelease -Pabi=arm64-v8a :vending-app:assembleHuaweiRelease
```

## License

Licensed under the Apache License, Version 2.0 (based on microG Project Team / MorpheApp/morphe-microg).
