#!/usr/bin/env bash

set -Eeuo pipefail

readonly SCRIPT_NAME="${0##*/}"
PACKAGE_MANAGER=""
APT_UPDATED=0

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

usage() {
  cat <<EOF
Usage: $SCRIPT_NAME [apt|pacman|dnf]

Install the command-line tools described in install.txt. If no package manager
is supplied, the script detects apt, pacman, or dnf from PATH.
EOF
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

detect_package_manager() {
  local requested="${1:-}"

  if [[ -n $requested ]]; then
    case "$requested" in
      apt|apt-get) PACKAGE_MANAGER="apt" ;;
      pacman) PACKAGE_MANAGER="pacman" ;;
      dnf) PACKAGE_MANAGER="dnf" ;;
      -h|--help)
        usage
        exit 0
        ;;
      *) die "Unsupported package manager '$requested'. Use apt, pacman, or dnf." ;;
    esac
    command_exists "$PACKAGE_MANAGER" || {
      [[ $PACKAGE_MANAGER == "apt" ]] && command_exists apt-get && return
      die "$PACKAGE_MANAGER was requested but was not found in PATH."
    }
    return
  fi

  if command_exists apt-get; then
    PACKAGE_MANAGER="apt"
  elif command_exists pacman; then
    PACKAGE_MANAGER="pacman"
  elif command_exists dnf; then
    PACKAGE_MANAGER="dnf"
  else
    die "Could not find apt, pacman, or dnf. Pass a supported package manager explicitly."
  fi
}

check_git_identity() {
  command_exists git || die "Git is not installed. Install Git, configure it, and run this script again."

  local git_name git_email
  git_name="$(git config --global --get user.name || true)"
  git_email="$(git config --global --get user.email || true)"

  if [[ -z $git_name || -z $git_email ]]; then
    cat >&2 <<'EOF'
Git's global user name and email must be configured before continuing.

Run:
  git config --global user.name "Your Name"
  git config --global user.email "you@example.com"

Then run this installer again. GitHub SSH access is also required to clone the
tmux-sessionizer repository.
EOF
    exit 1
  fi

  log "Git identity found: $git_name <$git_email>"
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

download_and_run() {
  local url="$1"
  shift
  local installer

  command_exists curl || install_if_missing curl curl
  installer="$(mktemp)"
  trap 'rm -f "${installer:-}"' RETURN
  curl --fail --show-error --silent --location "$url" --output "$installer"
  sh "$installer" "$@"
  rm -f "$installer"
  trap - RETURN
}

ensure_zsh_config_line() {
  local line="$1"
  local zshrc="$HOME/.zshrc"

  touch "$zshrc"
  if ! grep -Fqx "$line" "$zshrc"; then
    printf '\n%s\n' "$line" >> "$zshrc"
  fi
}

install_zsh() {
  install_if_missing zsh zsh

  local zsh_path current_shell
  zsh_path="$(command -v zsh)"
  current_shell="$(getent passwd "${USER:-$(id -un)}" 2>/dev/null | cut -d: -f7 || true)"
  current_shell="${current_shell:-${SHELL:-}}"

  if [[ $current_shell != "$zsh_path" ]]; then
    log "Changing the default shell to $zsh_path"
    if ! chsh -s "$zsh_path"; then
      warn "Could not change the default shell. Run: chsh -s '$zsh_path'"
    fi
  else
    log "zsh is already the default shell"
  fi
}

install_oh_my_zsh() {
  if [[ -d $HOME/.oh-my-zsh ]]; then
    log "Oh My Zsh is already installed"
    return
  fi

  log "Installing Oh My Zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes download_and_run \
    "https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh" --unattended
}

install_cli_tools() {
  local fd_package

  install_if_missing fzf fzf
  install_if_missing rg ripgrep

  if ! command_exists eza && ! command_exists exa; then
    log "Installing eza/exa"
    case "$PACKAGE_MANAGER" in
      apt)
        apt_update_once
        if apt-cache show eza 2>/dev/null | grep -q '^Package: eza$'; then
          install_packages eza
        elif apt-cache show exa 2>/dev/null | grep -q '^Package: exa$'; then
          install_packages exa
        else
          die "Neither eza nor exa is available from the configured apt repositories."
        fi
        ;;
      pacman|dnf) install_packages eza ;;
    esac
  else
    log "eza/exa is already installed"
  fi

  if command_exists bat || command_exists batcat; then
    log "bat is already installed"
  else
    log "Installing bat"
    install_packages bat
  fi

  case "$PACKAGE_MANAGER" in
    apt|dnf) fd_package="fd-find" ;;
    pacman) fd_package="fd" ;;
  esac
  if ! command_exists fd && ! command_exists fdfind; then
    log "Installing fd"
    install_packages "$fd_package"
  else
    log "fd is already installed"
  fi

  if ! command_exists bat && command_exists batcat; then
    ensure_zsh_config_line "alias bat='batcat'"
    log "Added a bat alias for Ubuntu/Debian's batcat binary"
  fi
  if ! command_exists fd && command_exists fdfind; then
    ensure_zsh_config_line "alias fd='fdfind'"
    log "Added an fd alias for the fdfind binary"
  fi
  if ! command_exists eza && command_exists exa; then
    ensure_zsh_config_line "alias eza='exa'"
    log "Added an eza alias for the exa binary"
  fi
}

install_zoxide() {
  if command_exists zoxide; then
    log "zoxide is already installed"
    return
  fi

  log "Installing zoxide"
  download_and_run "https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh"
}

install_carapace() {
  if command_exists carapace; then
    log "carapace is already installed"
    return
  fi

  log "Installing carapace"
  download_and_run "https://termux.carapace.sh"
}

install_tmux_sessionizer() {
  local destination="$HOME/.local/bin/tmux-sessionizer"
  local clone_dir source_file

  if command_exists tmux-sessionizer || [[ -x $destination ]]; then
    log "tmux-sessionizer is already installed"
    return
  fi

  log "Installing tmux-sessionizer"
  clone_dir="$(mktemp -d)"
  trap 'rm -rf "${clone_dir:-}"' RETURN
  git clone --depth 1 git@github.com:ThePrimeagen/tmux-sessionizer.git "$clone_dir"
  source_file="$clone_dir/tmux-sessionizer"
  [[ -f $source_file ]] || die "The cloned repository does not contain tmux-sessionizer."
  mkdir -p "$HOME/.local/bin"
  install -m 0755 "$source_file" "$destination"
  rm -rf "$clone_dir"
  trap - RETURN
}

install_node() {
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

  if [[ ! -s $NVM_DIR/nvm.sh ]]; then
    log "Installing nvm 0.40.6"
    download_and_run "https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.6/install.sh"
  else
    log "nvm is already installed"
  fi

  # nvm is a shell function, so it must be loaded before installing Node.
  # shellcheck source=/dev/null
  . "$NVM_DIR/nvm.sh"

  if nvm version 24 2>/dev/null | grep -q '^v24\.'; then
    log "Node.js 24 is already installed"
  else
    log "Installing Node.js 24"
    nvm install 24
  fi
  nvm alias default 24 >/dev/null

  log "Node.js version: $(node --version)"
  log "npm version: $(npm --version)"
}

install_rust() {
  if command_exists rustc && command_exists cargo; then
    log "Rust and Cargo are already installed"
    return
  fi

  log "Installing Rust and Cargo with rustup"
  download_and_run "https://sh.rustup.rs" -y
}

install_go() {
  if command_exists go; then
    log "Go is already installed"
    return
  fi

  case "$PACKAGE_MANAGER" in
    pacman) install_packages go ;;
    dnf) install_packages golang ;;
    apt) warn "Skipping Go: install.txt only defines Go installation for Arch and Fedora." ;;
  esac
}

install_yazi() {
  if command_exists yazi; then
    log "Yazi is already installed"
    return
  fi

  if [[ $PACKAGE_MANAGER == "pacman" ]]; then
    log "Installing Yazi and its optional dependencies"
    install_packages yazi ffmpeg 7zip jq poppler fd ripgrep fzf zoxide resvg imagemagick
  else
    warn "Skipping Yazi: install.txt only defines Yazi installation for Arch Linux."
  fi
}

install_lazygit() {
  if command_exists lazygit; then
    log "lazygit is already installed"
    return
  fi

  case "$PACKAGE_MANAGER" in
    pacman|dnf) install_packages lazygit ;;
    apt) warn "Skipping lazygit: install.txt only defines lazygit installation for Arch and Fedora." ;;
  esac
}

main() {
  (( $# <= 1 )) || die "Expected at most one argument."
  detect_package_manager "${1:-}"
  check_git_identity
  log "Using package manager: $PACKAGE_MANAGER"

  install_zsh
  install_oh_my_zsh
  install_cli_tools
  install_zoxide
  install_carapace
  install_if_missing tmux tmux
  install_tmux_sessionizer
  install_node
  install_rust
  install_go
  install_yazi
  install_lazygit

  cat <<'EOF'

Installation complete.

Optional tools to install if needed:
  - Atuin
  - Neovim
  - tree-sitter-cli
  - Nushell

Start a new shell session to pick up default-shell and PATH changes.
EOF
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  main "$@"
fi
