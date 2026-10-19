#!/usr/bin/env bash
# Neovim, the config from my_nvim_config, and the toolchains Mason builds with:
# python, node (nvm), cargo (rustup) and tree-sitter-cli (cargo binstall).

# shellcheck source=install/lib.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

readonly NVIM_CONFIG_SSH="git@github.com:Harii2K4/my_nvim_config.git"
readonly NVIM_CONFIG_HTTPS="https://github.com/Harii2K4/my_nvim_config.git"
readonly NVM_VERSION="v0.40.6"
readonly NODE_VERSION="24"

install_base_packages() {
  log "Installing Neovim and build dependencies"
  case "$PACKAGE_MANAGER" in
    pacman)
      install_packages neovim git curl unzip tar gzip ripgrep fd base-devel python python-pip
      ;;
    apt)
      install_packages neovim git curl unzip tar gzip ripgrep fd-find build-essential \
        python3 python3-pip python3-venv
      warn "apt's neovim is often older than the config needs; check 'nvim --version'."
      ;;
    dnf)
      install_packages neovim git curl unzip tar gzip ripgrep fd-find gcc gcc-c++ make \
        python3 python3-pip
      ;;
  esac
}

install_node() {
  # .zshrc loads nvm from ~/.config/nvm
  export NVM_DIR="${NVM_DIR:-$CONFIG_HOME/nvm}"

  if [[ ! -s $NVM_DIR/nvm.sh ]]; then
    log "Installing nvm $NVM_VERSION"
    mkdir -p "$NVM_DIR"
    PROFILE=/dev/null run_remote_script bash \
      "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh"
  else
    log "nvm is already installed"
  fi

  # nvm is a shell function and is not written for set -u.
  set +u
  # shellcheck source=/dev/null
  . "$NVM_DIR/nvm.sh"

  if nvm version "$NODE_VERSION" 2>/dev/null | grep -q "^v$NODE_VERSION\."; then
    log "Node.js $NODE_VERSION is already installed"
  else
    log "Installing Node.js $NODE_VERSION"
    nvm install "$NODE_VERSION"
  fi
  nvm alias default "$NODE_VERSION" >/dev/null
  nvm use default >/dev/null
  set -u

  log "Node.js $(node --version), npm $(npm --version)"
}

install_rust() {
  if command_exists rustc && command_exists cargo; then
    log "Rust and Cargo are already installed"
  else
    log "Installing Rust and Cargo with rustup"
    run_remote_script sh "https://sh.rustup.rs" -y
  fi

  # shellcheck source=/dev/null
  [[ -f $HOME/.cargo/env ]] && . "$HOME/.cargo/env"
  command_exists cargo || die "cargo is not on PATH after installing Rust."
}

install_tree_sitter_cli() {
  if ! command_exists cargo-binstall; then
    log "Installing cargo-binstall"
    run_remote_script bash \
      "https://raw.githubusercontent.com/cargo-bins/cargo-binstall/main/install-from-binstall-release.sh"
  fi

  if command_exists tree-sitter; then
    log "tree-sitter-cli is already installed"
  else
    log "Installing tree-sitter-cli"
    cargo binstall --no-confirm tree-sitter-cli
  fi
}

install_nvim_config() {
  local dest="$CONFIG_HOME/nvim" remote=""

  if [[ -d $dest/.git ]]; then
    remote="$(git -C "$dest" remote get-url origin 2>/dev/null || true)"
  fi

  if [[ $remote == "$NVIM_CONFIG_SSH" || $remote == "$NVIM_CONFIG_HTTPS" ]]; then
    log "Updating the Neovim config"
    git -C "$dest" pull --ff-only || warn "Could not fast-forward $dest, leaving it as is."
    return
  fi

  if [[ -e $dest ]]; then
    backup "$dest"
    rm -rf "$dest"
  fi

  log "Cloning the Neovim config into $dest"
  if ! git clone "$NVIM_CONFIG_SSH" "$dest"; then
    warn "SSH clone failed (no GitHub key on this machine?), trying HTTPS."
    git clone "$NVIM_CONFIG_HTTPS" "$dest"
  fi
}

sync_plugins() {
  log "Installing Neovim plugins"
  nvim --headless "+Lazy! sync" +qa || warn "Plugin sync failed; open nvim and run :Lazy sync."
}

main() {
  init_installer "$@"

  install_base_packages
  install_node
  install_rust
  install_tree_sitter_cli
  install_nvim_config
  sync_plugins

  print_backup_note
  cat <<'EOF'

Neovim ready. Mason installs its tools the first time you open nvim.
EOF
}

main "$@"
