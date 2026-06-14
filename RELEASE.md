# Releasing Once

## Build the app + DMG (what M9 produced)

```sh
# Release build into ./build/Release
xcodebuild -scheme Once -configuration Release -destination 'platform=macOS' \
  -derivedDataPath build/dd CONFIGURATION_BUILD_DIR="$PWD/build/Release" build

# Package a drag-install DMG (Once.app + /Applications symlink)
rm -rf build/dmgstage build/Once.dmg
mkdir -p build/dmgstage
cp -R build/Release/Once.app build/dmgstage/
ln -s /Applications build/dmgstage/Applications
hdiutil create -volname "Once" -srcfolder build/dmgstage -ov -format UDZO build/Once.dmg
```

The app icon is generated from `scripts/generate_icon.swift`:

```sh
swift scripts/generate_icon.swift Once/Assets.xcassets/AppIcon.appiconset
```

## Current limitation

The build is **ad-hoc signed** (`Signature=adhoc`, no Team ID) because this machine has
no Apple Developer signing identity. Gatekeeper will warn on first launch:
right-click the app → **Open** to bypass once. This is fine for local use, not for
distribution.

## To notarize (requires a paid Apple Developer account)

1. In Xcode, set the target's **Signing & Capabilities** → Team, so it signs with a
   **Developer ID Application** certificate (for direct distribution outside the App Store).
2. Build, then sign with hardened runtime (already enabled via `ENABLE_HARDENED_RUNTIME`):
   ```sh
   codesign --force --options runtime --timestamp \
     --sign "Developer ID Application: YOUR NAME (TEAMID)" \
     build/Release/Once.app
   ```
3. Create the DMG (as above), then submit for notarization:
   ```sh
   xcrun notarytool submit build/Once.dmg \
     --apple-id "you@example.com" --team-id "TEAMID" --password "app-specific-pw" \
     --wait
   ```
4. Staple the ticket so it verifies offline:
   ```sh
   xcrun stapler staple build/Once.dmg
   ```

For Setapp/App Store distribution the signing flow differs (App Store cert + altool/Transporter);
revisit when that channel is chosen.
