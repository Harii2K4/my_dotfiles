#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
APPIMAGE="${SCRIPT_DIR}/localsend"
BIN_DIR="${HOME}/.local/bin"
LINK_PATH="${BIN_DIR}/localsend"
EXTRACT_DIR="${SCRIPT_DIR}/squashfs-root"
LOGO_PATH="${SCRIPT_DIR}/localsend.png"

if [[ ! -f "${APPIMAGE}" ]]; then
  echo "Could not find AppImage at: ${APPIMAGE}" >&2
  exit 1
fi

chmod +x "${APPIMAGE}"

mkdir -p "${BIN_DIR}"
ln -sfn "${APPIMAGE}" "${LINK_PATH}"

rm -rf "${EXTRACT_DIR}"
(
  cd "${SCRIPT_DIR}"
  "${APPIMAGE}" --appimage-extract >/dev/null
)

icon="$(
  find "${EXTRACT_DIR}" -type f \
    \( -iname '*localsend*.png' -o -iname 'local-send*.png' -o -iname '*.png' \) \
    | sort -Vr \
    | head -n 1
)"

if [[ -z "${icon}" ]]; then
  icon="$(
    find "${EXTRACT_DIR}" -type f \
      \( -iname '*localsend*.svg' -o -iname 'local-send*.svg' -o -iname '*.svg' \) \
      | sort -Vr \
      | head -n 1
  )"
  LOGO_PATH="${SCRIPT_DIR}/localsend-logo.svg"
fi

if [[ -z "${icon}" ]]; then
  rm -rf "${EXTRACT_DIR}"
  echo "AppImage was set up, but no logo image was found in the extracted files." >&2
  exit 1
fi

cp "${icon}" "${LOGO_PATH}"
rm -rf "${EXTRACT_DIR}"

echo "AppImage is executable: ${APPIMAGE}"
echo "Symlink created: ${LINK_PATH} -> ${APPIMAGE}"
echo "Logo copied to: ${LOGO_PATH}"
