#!/usr/bin/env bash
set -euo pipefail

# Fill this in before running the script.
APPIMAGE_URL=""

INSTALL_DIR="/home/zora/Applications/Vscodium"
APPIMAGE_NAME="vscodium"
APPIMAGE_PATH="${INSTALL_DIR}/${APPIMAGE_NAME}"
BIN_DIR="${HOME}/.local/bin"
BIN_LINK="${BIN_DIR}/vscodium"
ICON_PATH="${INSTALL_DIR}/vscodium.png"
EXTRACT_DIR="${INSTALL_DIR}/squashfs-root"

if [[ -z "${APPIMAGE_URL}" ]]; then
  echo "APPIMAGE_URL is blank. Edit this script and paste the VSCodium AppImage curl URL first." >&2
  exit 1
fi

mkdir -p "${INSTALL_DIR}" "${BIN_DIR}"

tmp_dir="$(mktemp -d "${INSTALL_DIR}/.install-tmp.XXXXXX")"
cleanup() {
  rm -rf "${tmp_dir}"
}
trap cleanup EXIT

tmp_appimage="${tmp_dir}/${APPIMAGE_NAME}"

echo "Downloading VSCodium AppImage..."
curl -L --fail --show-error "${APPIMAGE_URL}" -o "${tmp_appimage}"
chmod 755 "${tmp_appimage}"

echo "Installing AppImage to ${APPIMAGE_PATH}..."
mv -f "${tmp_appimage}" "${APPIMAGE_PATH}"

echo "Creating symlink at ${BIN_LINK}..."
ln -sfn "${APPIMAGE_PATH}" "${BIN_LINK}"

echo "Extracting AppImage..."
(
  cd "${tmp_dir}"
  "${APPIMAGE_PATH}" --appimage-extract >/dev/null
)

if [[ ! -d "${tmp_dir}/squashfs-root" ]]; then
  echo "AppImage extraction failed: squashfs-root was not created." >&2
  exit 1
fi

echo "Updating extracted AppImage folder..."
rm -rf "${EXTRACT_DIR}"
mv "${tmp_dir}/squashfs-root" "${EXTRACT_DIR}"

echo "Copying logo to ${ICON_PATH}..."
icon_source=""
for candidate in \
  "${EXTRACT_DIR}/usr/share/icons/hicolor/512x512/apps/vscodium.png" \
  "${EXTRACT_DIR}/usr/share/icons/hicolor/256x256/apps/vscodium.png" \
  "${EXTRACT_DIR}/usr/share/icons/hicolor/128x128/apps/vscodium.png" \
  "${EXTRACT_DIR}/usr/share/codium/resources/app/resources/linux/code.png" \
  "${EXTRACT_DIR}/vscodium.png" \
  "${EXTRACT_DIR}/.DirIcon"; do
  if [[ -f "${candidate}" ]]; then
    icon_source="${candidate}"
    break
  fi
done

if [[ -z "${icon_source}" ]]; then
  echo "Could not find a VSCodium logo in the extracted AppImage." >&2
  exit 1
fi

cp -f "${icon_source}" "${ICON_PATH}"

echo "Removing extracted AppImage folder..."
rm -rf "${EXTRACT_DIR}"

echo "Done."
echo "AppImage: ${APPIMAGE_PATH}"
echo "Symlink:  ${BIN_LINK} -> ${APPIMAGE_PATH}"
echo "Logo:     ${ICON_PATH}"
