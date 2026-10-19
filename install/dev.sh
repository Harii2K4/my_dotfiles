#!/usr/bin/env bash
# Terminal environment: zsh + Oh My Zsh, CLI tools, tmux, yazi, lazygit, herdr,
# terminal emulators, and the session scripts in ~/.local/bin.

# shellcheck source=install/lib.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

# Commit of catppuccin/tmux this setup was built against.
readonly CATPPUCCIN_TMUX_COMMIT="b2f219c00609ea1772bcfbdae0697807184743e4"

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
  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

  if [[ -d $HOME/.oh-my-zsh ]]; then
    log "Oh My Zsh is already installed"
  else
    log "Installing Oh My Zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes run_remote_script sh \
      "https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh" --unattended
  fi

  # Third-party plugins listed in .zshrc
  clone_or_update https://github.com/Aloxaf/fzf-tab.git "$custom/plugins/fzf-tab"
  clone_or_update https://github.com/zsh-users/zsh-autosuggestions.git "$custom/plugins/zsh-autosuggestions"
}

install_cli_tools() {
  local fd_package

  install_if_missing git git
  install_if_missing curl curl
  install_if_missing fzf fzf
  install_if_missing rg ripgrep
  install_if_missing vim vim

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

  install_if_missing delta git-delta
  case "$PACKAGE_MANAGER" in
    pacman) install_if_missing gh github-cli ;;
    apt|dnf) install_if_missing gh gh ;;
  esac

  install_zoxide
  install_atuin
  install_carapace
}

# The distro binary names differ on Debian/Ubuntu; alias them in .zshrc.
add_debian_aliases() {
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

install_tmux() {
  local plugin="$CONFIG_HOME/tmux/plugins/catppuccin/tmux"

  install_if_missing tmux tmux

  if [[ ! -d $plugin/.git ]]; then
    log "Installing the catppuccin tmux theme"
    rm -rf "$plugin"
    git clone --quiet https://github.com/catppuccin/tmux.git "$plugin"
    git -C "$plugin" checkout --quiet "$CATPPUCCIN_TMUX_COMMIT"
  else
    log "catppuccin tmux theme is already installed"
  fi
}

install_tmux_sessionizer() {
  local clone_dir

  if [[ -x $BIN_DIR/tmux-sessionizer ]]; then
    log "tmux-sessionizer is already installed"
    return
  fi

  log "Installing tmux-sessionizer"
  clone_dir="$(mktemp -d)"
  trap 'rm -rf "${clone_dir:-}"' RETURN
  git clone --depth 1 --quiet https://github.com/ThePrimeagen/tmux-sessionizer.git "$clone_dir"
  [[ -f $clone_dir/tmux-sessionizer ]] || die "The cloned repository does not contain tmux-sessionizer."
  install -Dm0755 "$clone_dir/tmux-sessionizer" "$BIN_DIR/tmux-sessionizer"
  rm -rf "$clone_dir"
  trap - RETURN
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
    warn "Skipping Yazi: only Arch Linux is supported here."
  fi
}

install_lazygit() {
  if command_exists lazygit; then
    log "lazygit is already installed"
    return
  fi

  case "$PACKAGE_MANAGER" in
    pacman|dnf) install_packages lazygit ;;
    apt) warn "Skipping lazygit: only Arch and Fedora are supported here." ;;
  esac
}

install_herdr() {
  if command_exists herdr; then
    log "herdr is already installed"
    return
  fi

  log "Installing herdr"
  run_remote_script sh "https://herdr.dev/install.sh"
}

install_terminals() {
  if [[ $PACKAGE_MANAGER == "pacman" ]]; then
    install_if_missing ghostty ghostty
    install_if_missing kitty kitty
  else
    warn "Skipping ghostty and kitty packages: only Arch Linux is supported here."
  fi
}

copy_configs() {
  copy_config zshrc/.zshrc "$HOME/.zshrc"
  copy_config gitconfig/.gitconfig "$HOME/.gitconfig"
  copy_config vimrc/.vimrc "$HOME/.vimrc"

  copy_config tmux/.tmux.conf "$HOME/.tmux.conf"
  copy_config tmux/tmux.conf "$CONFIG_HOME/tmux/tmux.conf"
  copy_config tmux/catppuccin-flavor.sh "$CONFIG_HOME/tmux/catppuccin-flavor.sh"
  copy_config tmux-sessionizer/tmux-sessionizer.conf "$CONFIG_HOME/tmux-sessionizer/tmux-sessionizer.conf"

  copy_config bat "$CONFIG_HOME/bat"
  copy_config yazi "$CONFIG_HOME/yazi"
  copy_config lazygit "$CONFIG_HOME/lazygit"
  copy_config atuin "$CONFIG_HOME/atuin"
  copy_config herdr "$CONFIG_HOME/herdr"
  copy_config ghostty "$CONFIG_HOME/ghostty"
  copy_config kitty "$CONFIG_HOME/kitty"

  install_bin tmux-sessions-picker/tmux_sessions_picker
  install_bin herdr-sessionizer/herdr-sessionizer

  # Pick up the tokyonight theme that delta and bat use.
  if command_exists bat; then
    bat cache --build >/dev/null
  elif command_exists batcat; then
    batcat cache --build >/dev/null
  fi
}

main() {
  init_installer "$@"

  install_zsh
  install_oh_my_zsh
  install_cli_tools
  install_tmux
  install_tmux_sessionizer
  install_yazi
  install_lazygit
  install_herdr
  install_terminals
  copy_configs
  add_debian_aliases

  print_backup_note
  printf '\nDev environment ready. Start a new shell to pick up the changes.\n'
}

main "$@"
