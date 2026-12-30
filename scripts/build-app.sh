#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

export CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-/tmp/clang-module-cache}"
if [[ -z "${TMPDIR:-}" ]] || ! ( : > "${TMPDIR%/}/.iphonemirror-tmp-probe" ) 2>/dev/null; then
    export TMPDIR="/tmp"
else
    rm -f "${TMPDIR%/}/.iphonemirror-tmp-probe"
fi
SCRATCH_PATH="${SCRATCH_PATH:-/tmp/iphonemirror-build}"

APP_NAME="Miroir iPhone.app"
EXECUTABLE_NAME="iPhoneMirrorApp"
DIST_DIR="${REPO_ROOT}/dist"
APP_BUNDLE="${DIST_DIR}/${APP_NAME}"
CONTENTS_DIR="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"
INFO_PLIST="${CONTENTS_DIR}/Info.plist"
ICON_PATH="${RESOURCES_DIR}/AppIcon.icns"

mkdir -p "${CLANG_MODULE_CACHE_PATH}" "${TMPDIR}"

cd "${REPO_ROOT}"

echo "Building ${EXECUTABLE_NAME} (release, arm64)..."
swift build -c release --disable-sandbox --scratch-path "${SCRATCH_PATH}"

BIN_DIR="$(swift build -c release --disable-sandbox --scratch-path "${SCRATCH_PATH}" --show-bin-path)"
BUILT_BINARY="${BIN_DIR}/${EXECUTABLE_NAME}"

if [[ ! -x "${BUILT_BINARY}" ]]; then
    echo "Release binary not found at ${BUILT_BINARY}" >&2
    exit 1
fi

echo "Assembling ${APP_BUNDLE}..."
rm -rf "${APP_BUNDLE}"
mkdir -p "${MACOS_DIR}" "${RESOURCES_DIR}"

cp "${BUILT_BINARY}" "${MACOS_DIR}/${EXECUTABLE_NAME}"
chmod 755 "${MACOS_DIR}/${EXECUTABLE_NAME}"

echo "Generating AppIcon.icns..."
swift "${SCRIPT_DIR}/generate-icon.swift" "${ICON_PATH}"

cat > "${INFO_PLIST}" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>iPhoneMirror</string>
    <key>CFBundleDisplayName</key>
    <string>Miroir iPhone</string>
    <key>CFBundleIdentifier</key>
    <string>com.local.iphonemirror</string>
    <key>CFBundleExecutable</key>
    <string>iPhoneMirrorApp</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSCameraUsageDescription</key>
    <string>Miroir iPhone utilise l'autorisation Appareil photo requise par macOS pour afficher l'écran de votre iPhone connecté en USB-C.</string>
    <key>NSMicrophoneUsageDescription</key>
    <string>Miroir iPhone utilise l'accès audio pour restituer le son de votre iPhone connecté en USB-C.</string>
</dict>
</plist>
PLIST

plutil -lint "${INFO_PLIST}"

echo "Ad-hoc signing ${APP_BUNDLE}..."
codesign --force --deep --sign - "${APP_BUNDLE}"
codesign --verify --deep --strict "${APP_BUNDLE}"

file "${MACOS_DIR}/${EXECUTABLE_NAME}"

USER_APPS_DIR="${HOME}/Applications"
INSTALLED_BUNDLE="${USER_APPS_DIR}/${APP_NAME}"

if mkdir -p "${USER_APPS_DIR}" 2>/dev/null && [[ -w "${USER_APPS_DIR}" ]]; then
    rm -rf "${INSTALLED_BUNDLE}"
    if ditto "${APP_BUNDLE}" "${INSTALLED_BUNDLE}"; then
        echo "Installed to ${INSTALLED_BUNDLE}"
    else
        echo "Warning: could not copy app bundle to ${INSTALLED_BUNDLE}"
    fi
else
    echo "Skipped install to ${USER_APPS_DIR} (directory not writable)"
fi

echo "Done: ${APP_BUNDLE}"
