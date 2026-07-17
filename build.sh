#!/bin/bash
# ScreenshotTidy.swift → ~/Applications/ScreenshotTidy.app 빌드
# 메뉴바/Dock 아이콘 없는 백그라운드 정리기 (LSUIElement).
set -e

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/ScreenshotTidy.swift"
APP="$HOME/Applications/ScreenshotTidy.app"
MACOS="$APP/Contents/MacOS"
BIN="$MACOS/ScreenshotTidy"

mkdir -p "$MACOS" "$APP/Contents/Resources"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>ScreenshotTidy</string>
  <key>CFBundleDisplayName</key><string>스크린샷 정리기</string>
  <key>CFBundleIdentifier</key><string>com.aicoderlab.screenshottidy</string>
  <key>CFBundleExecutable</key><string>ScreenshotTidy</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

echo "컴파일 중..."
swiftc -O -swift-version 5 "$SRC" -o "$BIN" -framework AppKit

echo "빌드 완료: $APP"
echo "실행:    open \"$APP\""
