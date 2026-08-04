#!/usr/bin/env bash
set -euo pipefail

# Paste the official VSCodium AppImage URL here.
APPIMAGE_URL=""

INSTALL_DIR="${HOME}/Applications/Vscodium"
APPIMAGE_NAME="VSCodium.AppImage"
APPIMAGE_PATH="${INSTALL_DIR}/${APPIMAGE_NAME}"

BIN_DIR="${HOME}/.local/bin"
BIN_LINK="${BIN_DIR}/vscodium"
ICON_PATH="${INSTALL_DIR}/vscodium.png"

if [[ -z "${APPIMAGE_URL}" ]]; then
  echo "APPIMAGE_URL is blank. Paste the official VSCodium AppImage URL." >&2
  exit 1
fi

mkdir -p "${INSTALL_DIR}" "${BIN_DIR}"

tmp_dir="$(mktemp -d "${INSTALL_DIR}/.install-tmp.XXXXXX")"

cleanup() {
  rm -rf "${tmp_dir}"
}
trap cleanup EXIT

tmp_appimage="${tmp_dir}/${APPIMAGE_NAME}"
tmp_extract="${tmp_dir}/squashfs-root"

echo "Downloading VSCodium AppImage..."
curl \
  --location \
  --fail \
  --show-error \
  --silent \
  --retry 3 \
  --output "${tmp_appimage}" \
  "${APPIMAGE_URL}"

chmod 755 "${tmp_appimage}"

# Catch common cases where an HTML page was downloaded instead.
if ! file "${tmp_appimage}" | grep -qE 'ELF|AppImage'; then
  echo "Downloaded file does not appear to be an AppImage executable:" >&2
  file "${tmp_appimage}" >&2
  exit 1
fi

echo "Testing and extracting downloaded AppImage..."
(
  cd "${tmp_dir}"
  "${tmp_appimage}" --appimage-extract >/dev/null
)

if [[ ! -d "${tmp_extract}" ]]; then
  echo "AppImage extraction failed." >&2
  exit 1
fi

icon_source=""
for candidate in \
  "${tmp_extract}/usr/share/icons/hicolor/512x512/apps/vscodium.png" \
  "${tmp_extract}/usr/share/icons/hicolor/256x256/apps/vscodium.png" \
  "${tmp_extract}/usr/share/icons/hicolor/128x128/apps/vscodium.png" \
  "${tmp_extract}/usr/share/codium/resources/app/resources/linux/code.png" \
  "${tmp_extract}/vscodium.png" \
  "${tmp_extract}/.DirIcon"; do
  if [[ -f "${candidate}" ]]; then
    icon_source="${candidate}"
    break
  fi
done

if [[ -z "${icon_source}" ]]; then
  echo "Could not find a VSCodium icon in the AppImage." >&2
  exit 1
fi

echo "Installing AppImage..."
mv -f "${tmp_appimage}" "${APPIMAGE_PATH}"
chmod 755 "${APPIMAGE_PATH}"

echo "Installing icon..."
cp -fL "${icon_source}" "${ICON_PATH}"

echo "Creating command symlink..."
ln -sfn "${APPIMAGE_PATH}" "${BIN_LINK}"

echo
echo "Installed successfully."
echo "AppImage: ${APPIMAGE_PATH}"
echo "Command:  ${BIN_LINK}"
echo "Icon:     ${ICON_PATH}"
echo
echo "Version:"
"${APPIMAGE_PATH}" --version || true
