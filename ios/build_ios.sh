#!/usr/bin/env bash
# Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
# Proprietary source-available license — see LICENSE in the repository root.
# Build an unsigned IPA for arm64 iPhone from macOS (or a GitHub macOS runner).
# Usage: ios/build_ios.sh [tag]    (default tag: v1.3.0)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TAG="${1:-${TAG:-v1.3.0}}"
CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/build/ios}"
OUT_DIR="${OUT_DIR:-$ROOT/dist}"

cd "$ROOT"

rustup target add aarch64-apple-ios >/dev/null 2>&1 || true
cargo build --release --locked --target aarch64-apple-ios

xcodebuild \
  -project ios/GaranaAvatar.xcodeproj \
  -scheme GaranaAvatar \
  -sdk iphoneos \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP="$DERIVED_DATA/Build/Products/${CONFIGURATION}-iphoneos/GaranaAvatar.app"
if [ ! -d "$APP" ]; then
  echo "xcodebuild finished but $APP was not found" >&2
  exit 1
fi

# Cargo also emits a cdylib next to the staticlib for iOS. Xcode must link
# libgarena_avatar_core.a; linking the dylib leaves an absolute build-machine
# path in LC_LOAD_DYLIB and makes the app crash immediately on launch.
BIN="$APP/GaranaAvatar"
if [ ! -f "$BIN" ]; then
  echo "xcodebuild finished but $BIN was not found" >&2
  exit 1
fi
if otool -L "$BIN" | grep -Eq 'target/aarch64-apple-ios|libgarena_avatar_core\.dylib'; then
  echo "ERROR: $BIN links against a build-time dylib instead of the static Rust library:" >&2
  otool -L "$BIN" >&2
  exit 1
fi

STAGE="$ROOT/build/ipa"
rm -rf "$STAGE"
mkdir -p "$STAGE/Payload" "$OUT_DIR"
cp -R "$APP" "$STAGE/Payload/"

IPA="$OUT_DIR/GaranaAvatarChanger-${TAG}.ipa"
rm -f "$IPA"
(cd "$STAGE" && zip -qry "$IPA" Payload)

echo "IPA: $IPA"
ls -lh "$IPA"
