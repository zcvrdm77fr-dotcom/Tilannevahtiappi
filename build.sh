#!/bin/bash
set -euo pipefail
export COPYFILE_DISABLE=1
APP=out/Payload/Tilannevahti.app
mkdir -p "$APP"
VERSION="${GITHUB_RUN_NUMBER:-1}"
cat > "$APP/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleDevelopmentRegion</key><string>fi</string>
<key>CFBundleIdentifier</key><string>fi.tilannevahti.app</string>
<key>CFBundleDisplayName</key><string>Tilannevahti</string>
<key>CFBundleName</key><string>Tilannevahti</string>
<key>CFBundleExecutable</key><string>Tilannevahti</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>CFBundleSupportedPlatforms</key><array><string>iPhoneOS</string></array>
<key>UIDeviceFamily</key><array><integer>1</integer></array>
<key>MinimumOSVersion</key><string>17.0</string>
<key>LSRequiresIPhoneOS</key><true/>
<key>UILaunchScreen</key><dict/>
<key>UIApplicationSceneManifest</key><dict><key>UIApplicationSupportsMultipleScenes</key><false/></dict>
<key>UIBackgroundModes</key><array><string>fetch</string></array>
<key>BGTaskSchedulerPermittedIdentifiers</key><array><string>fi.tilannevahti.refresh</string></array>
<key>CFBundleIcons</key><dict><key>CFBundlePrimaryIcon</key><dict><key>CFBundleIconFiles</key><array><string>Icon60</string></array></dict></dict>
<key>UISupportedInterfaceOrientations</key><array><string>UIInterfaceOrientationPortrait</string></array>
</dict></plist>
PLIST
plutil -lint "$APP/Info.plist"
base64 -D -i icon.b64 -o "$APP/Icon60@3x.png"
sips -Z 120 "$APP/Icon60@3x.png" --out "$APP/Icon60@2x.png"
cp Resources/* "$APP/"
xcrun --sdk iphoneos swiftc -swift-version 5 -parse-as-library -O -target arm64-apple-ios17.0 -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" Sources/*.swift -o "$APP/Tilannevahti"
file "$APP/Tilannevahti" | grep arm64
(cd out && zip -qr Tilannevahti.ipa Payload && unzip -t Tilannevahti.ipa && shasum -a 256 Tilannevahti.ipa > SHA256.txt)
