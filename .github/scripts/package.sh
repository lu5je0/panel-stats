#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

target=${CARGO_TARGET_DIR:-target}
binary="$target/release/panel-stats-gpui"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$target/dist"

case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)
        dest="$stage/panel-stats"
        extension=linux/panel-stats@lu5je0
        mkdir -p "$dest"
        cp "$extension/"{metadata.json,stylesheet.css} "$dest/"
        esbuild "$extension/extension.ts" --bundle --format=esm --packages=external \
            --platform=neutral --target=es2022 --outfile="$dest/extension.js"
        node --input-type=module --check < "$dest/extension.js"
        # Nix substitutes the installed executable path after unpacking.
        grep -Fq '@panel-stats-gpui@' "$dest/extension.js"
        strip --strip-unneeded -o "$dest/panel-stats-gpui" "$binary"
        test -x "$dest/panel-stats-gpui"
        tar -czf "$target/dist/panel-stats-x86_64-linux.tar.gz" -C "$stage" panel-stats
        ;;
    Darwin-arm64)
        app="$stage/Panel Stats.app"
        contents="$app/Contents"
        icons="$stage/PanelStats.iconset"
        mkdir -p "$contents/MacOS" "$contents/Resources" "$icons"
        cp darwin/Info.plist "$contents/"
        cp darwin/macmon-LICENSE "$contents/Resources/"
        for size in 16 32 64 128 256 512; do
            icon="$icons/icon_${size}x$size"
            rsvg-convert -w "$size" -o "$icon.png" darwin/PanelStats.svg
            rsvg-convert -w "$((size * 2))" -o "$icon@2x.png" darwin/PanelStats.svg
        done
        iconutil -c icns -o "$contents/Resources/PanelStats.icns" "$icons"
        clang -O2 -Wall -fobjc-arc -fblocks -framework AppKit -framework CoreLocation \
            -framework QuartzCore darwin/main.m darwin/Login.m darwin/Rings.m \
            -o "$contents/MacOS/panel-stats"
        cp "$binary" "$contents/MacOS/panel-stats-gpui"
        strip -x "$contents/MacOS/"{panel-stats,panel-stats-gpui}
        codesign --force --sign - "$contents/MacOS/panel-stats-gpui"
        codesign --force --sign - "$app"
        codesign --verify --deep --strict "$app"
        COPYFILE_DISABLE=1 tar -czf "$target/dist/panel-stats-aarch64-darwin.tar.gz" \
            -C "$stage" "Panel Stats.app"
        ;;
    *)
        echo "Unsupported platform: $(uname -sm)" >&2
        exit 1
        ;;
esac
