# ByteNet Releases

Official release feed for ByteNet PC Lite and ByteNet Mobile in-app updates.

## How in-app updates work

Both apps check `updates.json` on this repository (with GitHub Releases API as a backup) on startup and in Settings.

- **ByteNet PC Lite** downloads `ByteNetLite.exe`, verifies the SHA-256 hash and Windows x64 PE header, replaces the executable safely, and restarts.
- **ByteNet Mobile** downloads `ByteNet-Mobile.apk`, verifies file size, and opens the Android installer.

## Publishing a new update

1. Bump the version in the app you are updating and build it:
   - Lite: `APP_VERSION` in `native/main.cpp` (and `package.json`), then run `build.ps1`.
   - Mobile: `versionName` and `versionCode` in `android/app/build.gradle`, plus `APP_VERSION` and `APP_VERSION_CODE` in `src/services/updater.ts`, then build the release APK.
2. Create a GitHub Release on this repo (for example tag `v1.0.1`) and attach `ByteNetLite.exe` and/or `ByteNet-Mobile.apk`.
3. Run `publish-release.ps1` to update `updates.json` with the exact file sizes and SHA-256 checksums and push it to `main`:

```powershell
# Release both Lite and Mobile under tag v1.0.1
.\publish-release.ps1 -Tag v1.0.1 -LiteVersion 1.0.1 -MobileVersion 1.0.1 -MobileVersionCode 2 -Notes "Bug fixes and improvements." -Push

# Or release only Lite
.\publish-release.ps1 -Tag lite-v1.0.2 -LiteVersion 1.0.2 -Notes "Faster stream loading." -Push

# Or release only Mobile
.\publish-release.ps1 -Tag mobile-v1.0.2 -MobileVersion 1.0.2 -MobileVersionCode 3 -Notes "Player stability fixes." -Push
```

Keep this repository **Public** so ByteNet apps can check for updates without needing a GitHub login.
