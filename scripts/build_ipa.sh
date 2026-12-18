#!/usr/bin/env bash
# 构建未签名 IPA：用 clang + ld64.lld + iPhoneOS SDK 直接交叉编译 Objective-C / UIKit 应用
# 用法: SDK=/path/to/iPhoneOS16.5.sdk bash scripts/build_ipa.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SDK="${SDK:-}"
if [ -z "$SDK" ]; then
  for cand in "$ROOT/iPhoneOS16.5.sdk" /tmp/iPhoneOS16.5.sdk /tmp/sdks/iPhoneOS16.5.sdk; do
    if [ -d "$cand/System/Library/Frameworks/UIKit.framework" ]; then SDK="$cand"; break; fi
  done
fi
[ -d "$SDK/System/Library/Frameworks/UIKit.framework" ] || { echo "未找到 iPhoneOS SDK，请通过 SDK 环境变量指定"; exit 1; }

CC="${CLANG:-clang}"
LD64="${LD64:-}"
if [ -z "$LD64" ]; then
  for cand in ld64.lld ld64.lld-14 ld64.lld-15 ld64.lld-16 ld64.lld-17 ld64.lld-18 ld64.lld-19 ld64.lld-20; do
    if command -v "$cand" >/dev/null 2>&1; then LD64="$(command -v "$cand")"; break; fi
  done
fi
[ -n "$LD64" ] || { echo "未找到 ld64.lld（Ubuntu: apt install lld）"; exit 1; }

VERSION="1.0.0"
BUILD_DIR="$ROOT/build"
OBJ_DIR="$BUILD_DIR/obj"
APP_DIR="$BUILD_DIR/Payload/DeviceInfo.app"
rm -rf "$BUILD_DIR"
mkdir -p "$OBJ_DIR" "$APP_DIR"

echo "== 编译 (arm64, iOS 15.0) =="
for f in src/*.m; do
  name="$(basename "$f" .m)"
  "$CC" -target arm64-apple-ios15.0 -isysroot "$SDK" -fobjc-arc -fblocks -O2 -I src -c "$f" -o "$OBJ_DIR/$name.o"
done

echo "== 链接 =="
"$LD64" -arch arm64 -platform_version ios 15.0 15.0 \
  -syslibroot "$SDK" -L"$SDK/usr/lib" \
  -o "$OBJ_DIR/DeviceInfo" "$OBJ_DIR"/*.o \
  -framework UIKit -framework Foundation -framework AdSupport \
  -framework AppTrackingTransparency -framework Network -framework QuartzCore \
  -lSystem -dead_strip

echo "== 组装 App Bundle =="
cp "$OBJ_DIR/DeviceInfo" "$APP_DIR/DeviceInfo"
chmod +x "$APP_DIR/DeviceInfo"
cp Support/Info.plist "$APP_DIR/Info.plist"

if [ ! -f "$ROOT/Design/AppIcon-1024.png" ]; then
  python3 "$ROOT/Design/icon_gen.py" "$ROOT/Design/AppIcon-1024.png"
fi

python3 - "$ROOT/Design/AppIcon-1024.png" "$APP_DIR" <<'PY'
import sys, pathlib
from PIL import Image
src = Image.open(sys.argv[1]).convert("RGB")
out = pathlib.Path(sys.argv[2])
for name, size in [("AppIcon60x60@2x.png", 120), ("AppIcon60x60@3x.png", 180), ("AppIcon60x60.png", 60),
                   ("AppIcon76x76~ipad.png", 76), ("AppIcon76x76@2x~ipad.png", 152), ("AppIcon83.5x83.5@2x~ipad.png", 167)]:
    src.resize((size, size), Image.LANCZOS).save(out / name, "PNG", optimize=True)
print("icons written")
PY

echo "== 打包 IPA =="
mkdir -p "$ROOT/dist"
rm -f "$ROOT/dist/"*.ipa 2>/dev/null || true
IPA="$ROOT/dist/DeviceInfo-${VERSION}-unsigned.ipa"
( cd "$BUILD_DIR" && zip -qry "$IPA" Payload )
ls -lh "$IPA"
unzip -l "$IPA"
