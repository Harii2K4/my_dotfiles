#!/usr/bin/env bash
set -euo pipefail

# Paste the official Helium AppImage URL here.
APPIMAGE_URL="https://github.com/imputnet/helium-linux/releases/download/0.15.1.1/helium-0.15.1.1-x86_64.AppImage"

INSTALL_DIR="${HOME}/Applications/Helium"
APPIMAGE_NAME="Helium.AppImage"
APPIMAGE_PATH="${INSTALL_DIR}/${APPIMAGE_NAME}"

BIN_DIR="${HOME}/.local/bin"
BIN_LINK="${BIN_DIR}/helium"

ICON_PATH="${INSTALL_DIR}/helium.png"

DESKTOP_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/applications"
DESKTOP_PATH="${DESKTOP_DIR}/helium.desktop"

if [[ -z "${APPIMAGE_URL}" ]]; then
  echo "APPIMAGE_URL is blank. Paste the official Helium AppImage URL." >&2
  exit 1
fi

# Only accept direct release assets from the official Helium Linux repository.
case "${APPIMAGE_URL}" in
  https://github.com/imputnet/helium-linux/releases/download/*)
    ;;
  *)
    echo "This is not a direct asset URL from the official Helium repository:" >&2
    echo "${APPIMAGE_URL}" >&2
    exit 1
    ;;
esac

for required_command in curl file; do
  if ! command -v "${required_command}" >/dev/null 2>&1; then
    echo "Required command not found: ${required_command}" >&2
    exit 1
  fi
done

mkdir -p \
  "${INSTALL_DIR}" \
  "${BIN_DIR}" \
  "${DESKTOP_DIR}"

tmp_dir="$(mktemp -d "${INSTALL_DIR}/.install-tmp.XXXXXX")"

cleanup() {
  rm -rf "${tmp_dir}"
}

trap cleanup EXIT

tmp_appimage="${tmp_dir}/${APPIMAGE_NAME}"
extract_dir="${tmp_dir}/squashfs-root"
tmp_icon="${tmp_dir}/helium.png"
tmp_desktop="${tmp_dir}/helium.desktop"

echo "Downloading Helium AppImage..."

curl \
  --location \
  --fail \
  --show-error \
  --silent \
  --retry 3 \
  --retry-delay 2 \
  --output "${tmp_appimage}" \
  "${APPIMAGE_URL}"

chmod 755 "${tmp_appimage}"

# Catch HTML error pages and other incorrect downloads.
if ! file --brief "${tmp_appimage}" | grep -q "ELF"; then
  echo "The downloaded file does not appear to be an AppImage executable:" >&2
  file "${tmp_appimage}" >&2
  exit 1
fi

echo "Testing and extracting the downloaded AppImage..."

(
  cd "${tmp_dir}"
  "${tmp_appimage}" --appimage-extract >/dev/null
)

if [[ ! -d "${extract_dir}" ]]; then
  echo "AppImage extraction failed: squashfs-root was not created." >&2
  exit 1
fi

echo "Finding the Helium icon..."

icon_source=""

for candidate in \
  "${extract_dir}/helium.png" \
  "${extract_dir}/.DirIcon" \
  "${extract_dir}/usr/share/icons/hicolor/512x512/apps/helium.png" \
  "${extract_dir}/usr/share/icons/hicolor/256x256/apps/helium.png" \
  "${extract_dir}/usr/share/icons/hicolor/128x128/apps/helium.png" \
  "${extract_dir}/opt/helium/product_logo_256.png" \
  "${extract_dir}/opt/helium/product_logo_128.png"; do

  if [[ -f "${candidate}" ]]; then
    icon_source="${candidate}"
    break
  fi
done

# Fallback in case upstream changes the icon location.
if [[ -z "${icon_source}" ]]; then
  icon_source="$(
    find "${extract_dir}" -type f \
      \( \
        -iname "helium*.png" \
        -o -iname "*helium*.png" \
        -o -iname "product_logo_*.png" \
      \) \
      -printf '%s\t%p\n' 2>/dev/null \
      | sort -nr \
      | awk '
          NR == 1 {
            sub(/^[^\t]*\t/, "")
            print
          }
        '
  )"
fi

if [[ -z "${icon_source}" || ! -f "${icon_source}" ]]; then
  echo "Could not find a Helium icon in the AppImage." >&2
  exit 1
fi

cp -fL "${icon_source}" "${tmp_icon}"

echo "Creating desktop launcher..."

cat >"${tmp_desktop}" <<EOF
[Desktop Entry]
Version=1.0
Name=Helium
GenericName=Web Browser
Comment=Access the Internet
Exec="${APPIMAGE_PATH}" %U
Terminal=false
Type=Application
Icon=${ICON_PATH}
Categories=Network;WebBrowser;
MimeType=application/pdf;application/xhtml+xml;application/xml;image/gif;image/jpeg;image/png;image/webp;text/html;text/xml;x-scheme-handler/http;x-scheme-handler/https;
StartupNotify=true
Actions=new-window;new-private-window;

[Desktop Action new-window]
Name=New Window
Exec="${APPIMAGE_PATH}" --new-window

[Desktop Action new-private-window]
Name=New Incognito Window
Exec="${APPIMAGE_PATH}" --incognito
EOF

chmod 644 "${tmp_desktop}"

# The existing installation is not replaced until the new AppImage has
# successfully downloaded, executed and extracted.
echo "Installing Helium AppImage..."

mv -f "${tmp_appimage}" "${APPIMAGE_PATH}"
chmod 755 "${APPIMAGE_PATH}"

echo "Installing icon..."

mv -f "${tmp_icon}" "${ICON_PATH}"
chmod 644 "${ICON_PATH}"

echo "Creating command symlink..."

ln -sfn "${APPIMAGE_PATH}" "${BIN_LINK}"

echo "Installing desktop launcher..."

mv -f "${tmp_desktop}" "${DESKTOP_PATH}"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "${DESKTOP_DIR}" >/dev/null 2>&1 || true
fi

echo
echo "Installed successfully."
echo "AppImage: ${APPIMAGE_PATH}"
echo "Command:  ${BIN_LINK}"
echo "Icon:     ${ICON_PATH}"
echo "Launcher: ${DESKTOP_PATH}"
echo
echo "Version:"
"${APPIMAGE_PATH}" --version || true
