#!/bin/bash
# Runs inside the iDroid macOS guest on the Linux ARM runner
# (workspace at /work/workspace). Same packaging flow as the mac
# runner: flutter pub get + dart tool/package.dart ios.
# APP_ENV / RELEASE_TAG / SUMS_NAME come from .arm-build-vars.sh,
# written by the host job before entering the guest.
set -x
cd /work/workspace || exit 1
# shellcheck disable=SC1091
. ./.arm-build-vars.sh
export HOME=/work/workspace/.trial-home
mkdir -p "$HOME"
export RUSTUP_HOME="$HOME/.rustup"
export CARGO_HOME="$HOME/.cargo"
export PATH="/work/workspace/.trial-tools/cmake/CMake.app/Contents/bin:/work/workspace/.trial-tools/flutter/bin:$HOME/.cargo/bin:$PATH"
export CI=true
git config --global --add safe.directory '*' 2>/dev/null
uname -a; sw_vers 2>/dev/null; xcodebuild -version
echo "=== flutter ==="
flutter --version || exit 11
echo "=== rustup ==="
/work/workspace/.trial-tools/rustup-init -y --default-toolchain stable || exit 12
export PATH="$HOME/.cargo/bin:$PATH"
cd concord || exit 1
rustup toolchain install || exit 13
rustup target add aarch64-apple-ios || exit 14
cd /work/workspace || exit 1
for d in services/host services/cli services/door services/mcp services/query services/tunnel plugins/bridge/rust; do
  (cd "$d" && rustup toolchain install && rustup target add aarch64-apple-ios) || exit 16
done
export IPHONEOS_DEPLOYMENT_TARGET=15.0
SDK=$(xcrun --sdk iphoneos --show-sdk-path) || exit 17
echo "SDK=$SDK"
export BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$SDK"
XCODE_LIBCLANG="$(xcode-select -p)/Toolchains/XcodeDefault.xctoolchain/usr/lib"
[ -f "$XCODE_LIBCLANG/libclang.dylib" ] && export LIBCLANG_PATH="$XCODE_LIBCLANG"
export SDKROOT="$SDK"
CLANG=$(xcrun --sdk iphoneos --find clang) || exit 18
export CC_aarch64_apple_ios="$CLANG"
export CXX_aarch64_apple_ios="$(xcrun --sdk iphoneos --find clang++)"
export AR_aarch64_apple_ios="$(xcrun --sdk iphoneos --find ar)"
export CFLAGS_aarch64_apple_ios="--sysroot=$SDK -miphoneos-version-min=15.0"
export CXXFLAGS_aarch64_apple_ios="$CFLAGS_aarch64_apple_ios"
rustup show || true
rustup target list --installed || true
echo "::warning::RUSTUP_HOME=$RUSTUP_HOME CARGO_HOME=$CARGO_HOME HOME=$HOME"
echo "=== flutter pub get ==="
flutter pub get || exit 15
echo "=== package ios (env=$APP_ENV tag=$RELEASE_TAG) ==="
set +e
dart tool/package.dart ios --env "$APP_ENV" --tag "$RELEASE_TAG" -v > package.log 2>&1
CODE=$?
set -e
tail -100 package.log
if [ "$CODE" -ne 0 ]; then
  grep -iE "^error|error:|error\[|panicked|failed|failure|exception|No such|not found|could not compile|undefined symbol|linker command|BUILD FAILED|The following build commands failed" package.log | head -40 | while IFS= read -r line; do
    echo "::error::PKG ${line:0:800}"
  done
  tail -60 package.log | while IFS= read -r line; do
    echo "::error::${line:0:900}"
  done
  exit "$CODE"
fi
ls -lh dist/
IPA=$(find dist -name '*.ipa' | head -1)
test -n "$IPA"
cp "$IPA" FlClash-unsigned.ipa
# The in-app updater refuses a package it cannot verify.
shasum -a 256 FlClash-unsigned.ipa > "$SUMS_NAME"
cat "$SUMS_NAME"
ls -lh FlClash-unsigned.ipa
unzip -l FlClash-unsigned.ipa | head -30
echo "ARM BUILD OK"
