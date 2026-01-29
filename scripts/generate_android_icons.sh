#!/usr/bin/env bash
set -euo pipefail

# generate_android_icons.sh
# Generate Android adaptive icon foreground/background images for all mipmap densities
# Usage:
#   ./scripts/generate_android_icons.sh --foreground /path/to/fg.png --out ./android/app/src/main/res --background-color '#1E88E5'
#   ./scripts/generate_android_icons.sh -f ./icons/fg.png -o ./android/app/src/main/res -b ./icons/bg.png
#
# Foreground: will be scaled down to leave safe padding (approx 66% of the full canvas)
# Background: if supplied as an image, will be scaled to fill the canvas; if supplied as a color, a solid PNG is generated.

PROGNAME=$(basename "$0")

default_out_dir="$(pwd)/android/app/src/main/res"

usage() {
  cat <<EOF
Usage: $PROGNAME -f FOREGROUND_PNG [-b BACKGROUND_PNG | -c BACKGROUND_COLOR] [-o OUT_RES_DIR]

Options:
  -f, --foreground   Path to source foreground PNG (prefer large, e.g. 1024x1024)
  -b, --background   Optional path to source background PNG
  -c, --bg-color     Optional background color (hex), e.g. '#FFFFFF' (used if -b not provided)
  -o, --out          Android res folder (default: $default_out_dir)
  -h, --help         Show this help

Examples:
  $PROGNAME -f ~/parallaxis/fg.png -c '#1E88E5'
  $PROGNAME -f ~/parallaxis/fg.png -b ~/parallaxis/bg.png -o ./android/app/src/main/res

This script requires ImageMagick (convert or magick) to be installed on your system.
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

FG=""
BG=""
BGCOLOR=""
OUT_DIR="$default_out_dir"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -f|--foreground)
      FG="$2"
      shift 2
      ;;
    -b|--background)
      BG="$2"
      shift 2
      ;;
    -c|--bg-color)
      BGCOLOR="$2"
      shift 2
      ;;
    -o|--out)
      OUT_DIR="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown arg: $1"
      usage
      exit 2
      ;;
  esac
done

if [[ -z "$FG" ]]; then
  echo "Error: foreground image (-f) is required"
  usage
  exit 2
fi

if [[ ! -f "$FG" ]]; then
  echo "Error: foreground file not found: $FG"
  exit 3
fi

if [[ -n "$BG" && ! -f "$BG" ]]; then
  echo "Error: background file not found: $BG"
  exit 4
fi

# Find ImageMagick binary (support v6 'convert' and v7 'magick')
if command -v magick >/dev/null 2>&1; then
  IM_CMD=(magick)
elif command -v convert >/dev/null 2>&1; then
  IM_CMD=(convert)
else
  echo "Error: ImageMagick is not installed (magick/convert not found). Install via 'brew install imagemagick' on macOS." >&2
  exit 5
fi

# Density -> final canvas size (px)
declare -a DENSITIES=(
  "mdpi:48"
  "hdpi:72"
  "xhdpi:96"
  "xxhdpi:144"
  "xxxhdpi:192"
)

# Fraction of canvas to use for the foreground artwork (safe zone)
# 0.66 means foreground artwork will occupy ~66% of the canvas and be centered, leaving ~17% padding each side
SAFE_FRACTION=0.66

echo "Output res dir: $OUT_DIR"

for entry in "${DENSITIES[@]}"; do
  density=${entry%%:*}
  size=${entry##*:}
  # compute artwork size = int(size * SAFE_FRACTION)
  art_size=$(awk -v s="$size" -v f="$SAFE_FRACTION" 'BEGIN{printf "%d", s * f}')

  dst_dir="$OUT_DIR/mipmap-${density}"
  mkdir -p "$dst_dir"

  fg_out="$dst_dir/ic_launcher_foreground.png"
  bg_out="$dst_dir/ic_launcher_background.png"

  echo "Generating $density -> canvas ${size}x${size}, artwork ${art_size}x${art_size}"

  # Resize foreground artwork to art_size then center it on transparent canvas of size x size
  "${IM_CMD[@]}" "$FG" -resize ${art_size}x${art_size} -gravity center -background none -extent ${size}x${size} "$fg_out"

  # Background: if BG provided, resize it to fill canvas; else if color provided, create solid color; else leave existing
  if [[ -n "$BG" ]]; then
    "${IM_CMD[@]}" "$BG" -resize ${size}x${size}\! -gravity center -background none -extent ${size}x${size} "$bg_out"
  elif [[ -n "$BGCOLOR" ]]; then
    # create solid color PNG
    "${IM_CMD[@]}" -size ${size}x${size} canvas:"${BGCOLOR}" "$bg_out"
  else
    echo "  Skipping background for $density (no -b or -c provided)"
  fi

done

# Also generate adaptive icon XML if missing (mipmap-anydpi-v26)
ANYDPI_DIR="$OUT_DIR/mipmap-anydpi-v26"
mkdir -p "$ANYDPI_DIR"
cat > "$ANYDPI_DIR/ic_launcher.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
EOF
cat > "$ANYDPI_DIR/ic_launcher_round.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
EOF

echo "Done. Files written to $OUT_DIR/mipmap-*/ic_launcher_*.png and $OUT_DIR/mipmap-anydpi-v26/ic_launcher*.xml"

echo "Next: run ./scripts/update_app_icons.sh or rebuild your app. Uninstall existing app from device/emulator before installing to ensure launcher caches are refreshed."
