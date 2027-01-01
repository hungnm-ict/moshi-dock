#!/bin/zsh
set -e
cd "${0:A:h}"
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
SDK=$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk
OUT=${OUT:-~/Library/Caches/moshi-dock-build}; OUT=${~OUT}; mkdir -p $OUT
APP="$OUT/Moshi Dock.app"
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
xcrun swiftc -sdk $SDK -target arm64-apple-macos26.0 -module-name MoshiDock -swift-version 5 ${=FAST:--O -wmo} -parse-as-library Sources/*.swift -o "$APP/Contents/MacOS/MoshiDock"
xcrun clang -isysroot $SDK -target arm64-apple-macos26.0 -O2 -fobjc-arc -dynamiclib -framework Foundation Helper/now.m -o "$APP/Contents/Resources/now.dylib"
cat > "$APP/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>net.hungnm.moshidock</string>
<key>CFBundleName</key><string>Moshi Dock</string>
<key>CFBundleDisplayName</key><string>Moshi Dock</string>
<key>CFBundleExecutable</key><string>MoshiDock</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleDevelopmentRegion</key><string>vi</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
<key>NSAppleEventsUsageDescription</key><string>Moshi Dock cần quyền này để xem bài đang phát, điều khiển trình phát và dọn Thùng rác.</string>
<key>NSMicrophoneUsageDescription</key><string>Moshi Dock dùng micro khi bạn bấm ghi âm hoặc quay video kèm micro.</string>
<key>NSCalendarsFullAccessUsageDescription</key><string>Moshi Dock hiện sự kiện kế tiếp của bạn trên dock.</string>
<key>NSDownloadsFolderUsageDescription</key><string>Moshi Dock hiện các tệp mới nhất trong thư mục này.</string>
<key>NSDocumentsFolderUsageDescription</key><string>Moshi Dock hiện các tệp mới nhất trong thư mục này.</string>
<key>NSDesktopFolderUsageDescription</key><string>Moshi Dock hiện các tệp mới nhất trong thư mục này.</string>
</dict></plist>
P
if [[ ! -f $OUT/AppIcon.icns || Sources/App.swift -nt $OUT/AppIcon.icns ]]; then
  "$APP/Contents/MacOS/MoshiDock" --icon $OUT/icon.png
  rm -rf $OUT/i.iconset; mkdir -p $OUT/i.iconset
  for s in 16 32 128 256 512; do
    sips -z $s $s $OUT/icon.png --out $OUT/i.iconset/icon_${s}x${s}.png >/dev/null
    sips -z $((s*2)) $((s*2)) $OUT/icon.png --out $OUT/i.iconset/icon_${s}x${s}@2x.png >/dev/null
  done
  iconutil -c icns $OUT/i.iconset -o $OUT/AppIcon.icns; rm -rf $OUT/i.iconset
fi
cp $OUT/AppIcon.icns "$APP/Contents/Resources/"
cp -R Assets/en.lproj "$APP/Contents/Resources/"
cp Assets/shortcut/nhap-ghi-am.shortcut "$APP/Contents/Resources/"
cp -R Assets/pets Assets/cast Assets/sprites Assets/things "$APP/Contents/Resources/"
cp Assets/fluent/LICENSE.txt "$APP/Contents/Resources/pets/LICENSE-fluent-emoji.txt"
xattr -cr "$APP"
ID=${SIGN_ID:-$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')}
codesign --force --timestamp=none --sign "${ID:--}" "$APP"
echo "OK $APP"
