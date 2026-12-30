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

APP_NAME="iPhone Mirror.app"
LEGACY_APP_NAME="Miroir iPhone.app"
EXECUTABLE_NAME="iPhoneMirrorApp"
DIST_DIR="${REPO_ROOT}/dist"
APP_BUNDLE="${DIST_DIR}/${APP_NAME}"
LEGACY_DIST_BUNDLE="${DIST_DIR}/${LEGACY_APP_NAME}"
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
rm -rf "${APP_BUNDLE}" "${LEGACY_DIST_BUNDLE}"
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
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>fr</string>
        <string>es</string>
        <string>de</string>
        <string>it</string>
        <string>pt</string>
        <string>ja</string>
        <string>zh-Hans</string>
    </array>
    <key>CFBundleName</key>
    <string>iPhoneMirror</string>
    <key>CFBundleDisplayName</key>
    <string>iPhone Mirror</string>
    <key>LSHasLocalizedDisplayName</key>
    <true/>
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
    <string>iPhone Mirror uses the Camera permission required by macOS to display the screen of your iPhone connected over USB-C.</string>
    <key>NSMicrophoneUsageDescription</key>
    <string>iPhone Mirror uses audio access to play sound from your iPhone connected over USB-C.</string>
</dict>
</plist>
PLIST

write_infoplist_strings() {
    local lang="$1"
    local display_name="$2"
    local camera_usage="$3"
    local mic_usage="$4"
    local lproj_dir="${RESOURCES_DIR}/${lang}.lproj"
    local strings_file="${lproj_dir}/InfoPlist.strings"

    mkdir -p "${lproj_dir}"
    cat > "${strings_file}" <<EOF
"CFBundleDisplayName" = "${display_name}";
"NSCameraUsageDescription" = "${camera_usage}";
"NSMicrophoneUsageDescription" = "${mic_usage}";
EOF
    plutil -lint "${strings_file}"
}

echo "Generating localized InfoPlist.strings for 8 languages..."
write_infoplist_strings \
    "en" \
    "iPhone Mirror" \
    "iPhone Mirror uses the Camera permission required by macOS to display the screen of your iPhone connected over USB-C." \
    "iPhone Mirror uses audio access to play sound from your iPhone connected over USB-C."

write_infoplist_strings \
    "fr" \
    "Miroir iPhone" \
    "Miroir iPhone utilise l'autorisation Appareil photo requise par macOS pour afficher l'écran de votre iPhone connecté en USB-C." \
    "Miroir iPhone utilise l'accès audio pour restituer le son de votre iPhone connecté en USB-C."

write_infoplist_strings \
    "es" \
    "Espejo iPhone" \
    "Espejo iPhone utiliza el permiso de Cámara requerido por macOS para mostrar la pantalla de tu iPhone conectado por USB-C." \
    "Espejo iPhone utiliza el acceso de audio para reproducir el sonido de tu iPhone conectado por USB-C."

write_infoplist_strings \
    "de" \
    "iPhone-Spiegel" \
    "iPhone-Spiegel verwendet die von macOS erforderliche Kameraberechtigung, um den Bildschirm deines per USB-C verbundenen iPhones anzuzeigen." \
    "iPhone-Spiegel verwendet den Audiozugriff, um den Ton deines per USB-C verbundenen iPhones wiederzugeben."

write_infoplist_strings \
    "it" \
    "Specchio iPhone" \
    "Specchio iPhone utilizza l'autorizzazione Fotocamera richiesta da macOS per mostrare lo schermo del tuo iPhone collegato via USB-C." \
    "Specchio iPhone utilizza l'accesso audio per riprodurre l'audio del tuo iPhone collegato via USB-C."

write_infoplist_strings \
    "pt" \
    "Espelho iPhone" \
    "Espelho iPhone usa a permissão de Câmera exigida pelo macOS para exibir a tela do seu iPhone conectado via USB-C." \
    "Espelho iPhone usa o acesso de áudio para reproduzir o som do seu iPhone conectado via USB-C."

write_infoplist_strings \
    "ja" \
    "iPhoneミラー" \
    "iPhoneミラーは、USB-C接続されたiPhoneの画面を表示するためにmacOSで必要なカメラ権限を使用します。" \
    "iPhoneミラーは、USB-C接続されたiPhoneの音声を再生するためにオーディオアクセスを使用します。"

write_infoplist_strings \
    "zh-Hans" \
    "iPhone 镜像" \
    "iPhone 镜像使用 macOS 所需的相机权限来显示通过 USB-C 连接的 iPhone 屏幕。" \
    "iPhone 镜像使用音频访问权限来播放通过 USB-C 连接的 iPhone 声音。"

plutil -lint "${INFO_PLIST}"

echo "Ad-hoc signing ${APP_BUNDLE}..."
codesign --force --deep --sign - "${APP_BUNDLE}"
codesign --verify --deep --strict "${APP_BUNDLE}"

file "${MACOS_DIR}/${EXECUTABLE_NAME}"

USER_APPS_DIR="${HOME}/Applications"
INSTALLED_BUNDLE="${USER_APPS_DIR}/${APP_NAME}"
LEGACY_INSTALLED_BUNDLE="${USER_APPS_DIR}/${LEGACY_APP_NAME}"

if mkdir -p "${USER_APPS_DIR}" 2>/dev/null && [[ -w "${USER_APPS_DIR}" ]]; then
    rm -rf "${LEGACY_INSTALLED_BUNDLE}" "${INSTALLED_BUNDLE}"
    if ditto "${APP_BUNDLE}" "${INSTALLED_BUNDLE}"; then
        echo "Installed to ${INSTALLED_BUNDLE}"
    else
        echo "Warning: could not copy app bundle to ${INSTALLED_BUNDLE}"
    fi
else
    echo "Skipped install to ${USER_APPS_DIR} (directory not writable)"
fi

echo "Done: ${APP_BUNDLE}"
