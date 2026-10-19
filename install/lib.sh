# shellcheck shell=bash
# Shared helpers for the installers in this directory. Source it, don't run it.

set -Eeuo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN_DIR="$HOME/.local/bin"
BACKUP_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
PACKAGE_MANAGER=""
APT_UPDATED=0

export PATH="$BIN_DIR:$HOME/.cargo/bin:$PATH"

log() {
  printf '\n==> %s\n' "$*"
}

warn() {
  printf 'Warning: %s\n' "$*" >&2
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

run_as_root() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command_exists sudo; then
    sudo "$@"
  else
    die "This operation needs root privileges, but sudo is not installed."
  fi
}

# Every installer takes an optional package manager as its only argument.
init_installer() {
  (( $# <= 1 )) || die "Expected at most one argument."
  case "${1:-}" in
    -h|--help)
      printf 'Usage: %s [apt|pacman|dnf]\n' "${0##*/}"
      exit 0
      ;;
  esac
  detect_package_manager "${1:-}"
  log "Using package manager: $PACKAGE_MANAGER"
}

detect_package_manager() {
  local requested="${1:-}"

  if [[ -n $requested ]]; then
    case "$requested" in
      apt|apt-get) PACKAGE_MANAGER="apt" ;;
      pacman) PACKAGE_MANAGER="pacman" ;;
      dnf) PACKAGE_MANAGER="dnf" ;;
      *) die "Unsupported package manager '$requested'. Use apt, pacman, or dnf." ;;
    esac
    command_exists "$PACKAGE_MANAGER" || {
      [[ $PACKAGE_MANAGER == "apt" ]] && command_exists apt-get && return
      die "$PACKAGE_MANAGER was requested but was not found in PATH."
    }
    return
  fi

  if command_exists pacman; then
    PACKAGE_MANAGER="pacman"
  elif command_exists apt-get; then
    PACKAGE_MANAGER="apt"
  elif command_exists dnf; then
    PACKAGE_MANAGER="dnf"
  else
    die "Could not find apt, pacman, or dnf. Pass a supported package manager explicitly."
  fi
}

apt_update_once() {
  if (( APT_UPDATED == 0 )); then
    log "Refreshing apt package metadata"
    run_as_root apt-get update
    APT_UPDATED=1
  fi
}

install_packages() {
  (( $# > 0 )) || return 0

  case "$PACKAGE_MANAGER" in
    apt)
      apt_update_once
      run_as_root apt-get install -y "$@"
      ;;
    pacman)
      run_as_root pacman -S --needed --noconfirm "$@"
      ;;
    dnf)
      run_as_root dnf install -y "$@"
      ;;
  esac
}

install_if_missing() {
  local command_name="$1"
  shift

  if command_exists "$command_name"; then
    log "$command_name is already installed"
    return
  fi

  log "Installing $command_name"
  install_packages "$@"
}

# run_remote_script <sh|bash> <url> [args...]
run_remote_script() {
  local shell="$1" url="$2"
  shift 2
  local installer

  command_exists curl || install_packages curl
  installer="$(mktemp)"
  trap 'rm -f "${installer:-}"' RETURN
  curl --fail --show-error --silent --location --proto '=https' "$url" --output "$installer"
  "$shell" "$installer" "$@"
  rm -f "$installer"
  trap - RETURN
}

# Shallow-clones a repo, or fast-forwards it if it is already there.
clone_or_update() {
  local url="$1" dest="$2"

  if [[ -d $dest/.git ]]; then
    log "Updating $dest"
    git -C "$dest" pull --ff-only --quiet || warn "Could not update $dest, leaving it as is."
  else
    log "Cloning $url into $dest"
    mkdir -p "$(dirname "$dest")"
    git clone --depth 1 --quiet "$url" "$dest"
  fi
}

backup() {
  local target="$1" rel saved
  rel="${target#"$HOME"/}"
  saved="$BACKUP_DIR/$rel"
  mkdir -p "$(dirname "$saved")"
  cp -a "$target" "$saved"
  printf '    backed up %s -> %s\n' "$target" "$saved"
}

# Copies one file, backing up the existing one first if it differs.
copy_file() {
  local src="$1" dest="$2"

  # A symlink here usually points back into this repo; replace it with a real file.
  [[ -L $dest ]] && rm "$dest"
  if [[ -f $dest ]]; then
    cmp -s "$src" "$dest" && return
    backup "$dest"
  fi
  mkdir -p "$(dirname "$dest")"
  cp --preserve=mode "$src" "$dest"
}

# copy_config <path in repo> <destination>
# Directories are merged into the destination: files from the repo overwrite
# their counterparts, anything else already there (state, caches) is kept.
copy_config() {
  local src="$DOTFILES/$1" dest="$2" file

  [[ -e $src ]] || die "$1 is missing from the dotfiles repo."
  log "Copying $1 -> $dest"

  if [[ -L $dest ]]; then
    printf '    replacing symlink %s with a copy\n' "$dest"
    rm "$dest"
  fi

  if [[ -d $src ]]; then
    while IFS= read -r -d '' file; do
      copy_file "$file" "$dest/${file#"$src"/}"
    done < <(find "$src" -type f -print0)
  else
    copy_file "$src" "$dest"
  fi
}

# install_bin <path in repo> [name]: puts an executable in ~/.local/bin.
install_bin() {
  local src="$DOTFILES/$1" name="${2:-${1##*/}}"

  [[ -f $src ]] || die "$1 is missing from the dotfiles repo."
  log "Installing $name into $BIN_DIR"
  copy_file "$src" "$BIN_DIR/$name"
  chmod 0755 "$BIN_DIR/$name"
}

# Shell helpers that both zsh (dev.sh) and nushell (nu.sh) are configured for.

install_zoxide() {
  install_if_missing zoxide zoxide
}

install_atuin() {
  if command_exists atuin || [[ -x $HOME/.atuin/bin/atuin ]]; then
    log "atuin is already installed"
    return
  fi

  log "Installing atuin"
  if [[ $PACKAGE_MANAGER == "pacman" ]]; then
    install_packages atuin
  else
    run_remote_script sh "https://setup.atuin.sh" --non-interactive
  fi
}

install_carapace() {
  local arch tag tmp

  if command_exists carapace; then
    log "carapace is already installed"
    return
  fi

  # On Arch carapace is only in the AUR, which is installed by hand.
  if [[ $PACKAGE_MANAGER == "pacman" ]]; then
    warn "Skipping carapace: install carapace-bin from the AUR."
    return
  fi

  log "Installing carapace"

  case "$(uname -m)" in
    x86_64) arch=amd64 ;;
    aarch64) arch=arm64 ;;
    *) warn "Skipping carapace: no release binary for $(uname -m)."; return ;;
  esac
  tag="$(curl -fsSL https://api.github.com/repos/carapace-sh/carapace-bin/releases/latest |
    sed -n 's/.*"tag_name": *"v\([^"]*\)".*/\1/p')"
  [[ -n $tag ]] || { warn "Could not find the latest carapace release."; return; }

  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/carapace-sh/carapace-bin/releases/download/v$tag/carapace-bin_${tag}_linux_${arch}.tar.gz" |
    tar -xz -C "$tmp" carapace
  install -Dm0755 "$tmp/carapace" "$BIN_DIR/carapace"
  rm -rf "$tmp"
}

print_backup_note() {
  if [[ -d $BACKUP_DIR ]]; then
    printf '\nFiles that were overwritten are saved in %s\n' "$BACKUP_DIR"
  fi
}
