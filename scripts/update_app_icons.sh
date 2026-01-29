#!/usr/bin/env bash
# Copy a prepared set of Android and iOS icon files into the project
# Usage:
#   ./scripts/update_app_icons.sh /path/to/parallaxis-icons
# The source directory must contain two subfolders: `android` and `ios`.
# - android/ should contain mipmap-*/ic_launcher.png and ic_launcher_foreground.png and ic_notification.png
# - ios/ should contain the files matching the contents of ios/Mattermost/Images.xcassets/AppIcon.appiconset

set -euo pipefail

SRC_DIR=${1:-}
if [ -z "$SRC_DIR" ]; then
  echo "Usage: $0 /path/to/icon-set"
  exit 2
fi

if [ ! -d "$SRC_DIR" ]; then
  echo "Source directory does not exist: $SRC_DIR"
  exit 3
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
echo "Project root: $ROOT_DIR"

ANDROID_DST="$ROOT_DIR/android/app/src/main/res"
IOS_DST="$ROOT_DIR/ios/Mattermost/Images.xcassets/AppIcon.appiconset"

if [ -d "$SRC_DIR/android" ]; then
  echo "Updating Android mipmap resources..."
  for d in "$SRC_DIR/android"/*; do
    if [ -d "$d" ]; then
      name="$(basename "$d")"
      dst_dir="$ANDROID_DST/$name"
      if [ -d "$dst_dir" ]; then
        echo "Copying contents of $d -> $dst_dir"
        cp -v "$d"/* "$dst_dir/" || true
      else
        echo "Creating $dst_dir and copying" 
        mkdir -p "$dst_dir"
        cp -v "$d"/* "$dst_dir/"
      fi
    fi
  done
else
  echo "No android/ folder in source; skipping Android update."
fi

if [ -d "$SRC_DIR/ios" ]; then
  echo "Updating iOS AppIcon.appiconset..."
  if [ -d "$IOS_DST" ]; then
    cp -v "$SRC_DIR/ios"/* "$IOS_DST/" || true
  else
    echo "Creating $IOS_DST and copying"
    mkdir -p "$IOS_DST"
    cp -v "$SRC_DIR/ios"/* "$IOS_DST/"
  fi
else
  echo "No ios/ folder in source; skipping iOS update."
fi

echo "Done. Next steps: rebuild Android and/or iOS to see the updated icon."
echo "Android: cd $ROOT_DIR && npm run android"
echo "iOS: cd $ROOT_DIR && npm run pod-install && npm run ios --simulator \"iPhone 14\""
