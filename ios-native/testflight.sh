#!/bin/bash
# Run from the repository root on macOS with Xcode 26 and XcodeGen.
set -euo pipefail
cd "$(dirname "$0")/.."
mode=${1:-check}
case "$mode" in
  check|upload) ;;
  *) echo "Use check or upload" >&2; exit 2 ;;
esac
build=${BUILD_NUMBER:-8}
[[ "$build" =~ ^[1-9][0-9]{0,8}$ ]] || exit 2
if [[ "$mode" == upload ]]; then
  : "${APPLE_TEAM_ID:?}" "${ASC_KEY_ID:?}" "${ASC_ISSUER_ID:?}" "${ASC_KEY_PATH:?}"
  test -s "$ASC_KEY_PATH"
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 ios-native/tools/generate-icon.py
(cd ios-native && xcodegen generate --spec project.yml)
plist=ios-native/Sources/Info.plist
cp "$plist" "$tmp/original.plist"
trap 'cp "$tmp/original.plist" "$plist"; rm -rf "$tmp"' EXIT
plutil -replace CFBundleShortVersionString -string 1.0 "$plist"
plutil -replace CFBundleVersion -string "$build" "$plist"
args=(-project ios-native/Budviva.xcodeproj -scheme Budviva -configuration Release -destination generic/platform=iOS -archivePath "$tmp/Budviva.xcarchive" TARGETED_DEVICE_FAMILY=1 ASSETCATALOG_COMPILER_APPICON_NAME=AppIcon)
if [[ "$mode" == upload ]]; then
  auth=(-allowProvisioningUpdates -authenticationKeyPath "$ASC_KEY_PATH" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")
  # Ephemeral runners have no persistent Apple Development private key.
  # Sign locally for the archive, then use Apple distribution signing at export.
  args+=(CODE_SIGN_IDENTITY=- AD_HOC_CODE_SIGNING_ALLOWED=YES
         DEVELOPMENT_TEAM="$APPLE_TEAM_ID" CODE_SIGN_STYLE=Automatic)
else
  args+=(CODE_SIGNING_ALLOWED=NO)
fi
xcodebuild "${args[@]}" archive
app="$tmp/Budviva.xcarchive/Products/Applications/Budviva.app"
for pair in "CFBundleIdentifier com.budviva.app" "CFBundleShortVersionString 1.0" "CFBundleVersion $build"; do
  test "$(plutil -extract "${pair%% *}" raw -o - "$app/Info.plist")" = "${pair#* }"
done
python3 - "$app/Info.plist" <<'PY'
import plistlib, sys
with open(sys.argv[1], 'rb') as fp:
    family = plistlib.load(fp).get('UIDeviceFamily')
if family != [1]:
    sys.exit(f"::error::Expected iPhone only [1], got {family}")
print("UIDeviceFamily verified: iPhone only [1]")
PY
test -s "$app/Assets.car"
xcrun lipo "$app/Budviva" -verify_arch arm64
if [[ "$mode" == check ]]; then echo "Release 1.0 ($build) checked without signing"; exit 0; fi
codesign --verify --deep --strict "$app"
python3 - "$tmp/export.plist" <<'PY'
import os,plistlib,sys
with open(sys.argv[1],"wb") as out:
    plistlib.dump(dict(method="app-store-connect",destination="upload",teamID=os.environ["APPLE_TEAM_ID"],
                      signingStyle="automatic",manageAppVersionAndBuildNumber=False,uploadSymbols=True),out)
PY
xcodebuild -exportArchive -archivePath "$tmp/Budviva.xcarchive" -exportOptionsPlist "$tmp/export.plist" -exportPath "$tmp/export" "${auth[@]}"
