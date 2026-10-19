#!/usr/bin/env bash
# Nushell with starship, plus the atuin, carapace and zoxide hooks config.nu uses.

# shellcheck source=install/lib.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

install_nushell() {
  if command_exists nu; then
    log "Nushell is already installed"
    return
  fi

  case "$PACKAGE_MANAGER" in
    pacman|dnf) install_packages nushell ;;
    apt)
      if command_exists cargo-binstall; then
        log "Installing Nushell with cargo binstall"
        cargo binstall --no-confirm nu
      else
        die "Nushell is not packaged for apt. Run install/nvim.sh first for cargo-binstall."
      fi
      ;;
  esac
}

install_starship() {
  if command_exists starship; then
    log "starship is already installed"
    return
  fi

  log "Installing starship"
  if [[ $PACKAGE_MANAGER == "pacman" ]]; then
    install_packages starship
  else
    run_remote_script sh "https://starship.rs/install.sh" --yes --bin-dir "$BIN_DIR"
  fi
}

# config.nu sources these files instead of generating them, so create them here.
generate_init_files() {
  local atuin_bin

  atuin_bin="$(command -v atuin || printf '%s' "$HOME/.atuin/bin/atuin")"
  if [[ -x $atuin_bin ]]; then
    log "Generating atuin's nushell init"
    mkdir -p "$HOME/.local/share/atuin"
    "$atuin_bin" init nu > "$HOME/.local/share/atuin/init.nu"
  else
    warn "atuin is missing, so ~/.local/share/atuin/init.nu was not generated."
  fi

  if command_exists carapace; then
    log "Generating carapace's nushell completions"
    mkdir -p "$HOME/.cache/nushell"
    carapace _carapace nushell > "$HOME/.cache/nushell/carapace.nu"
  fi
}

main() {
  init_installer "$@"

  install_nushell
  install_starship
  install_atuin
  install_carapace
  install_zoxide

  copy_config nushell "$CONFIG_HOME/nushell"
  # starship only reads ~/.config/starship.toml unless STARSHIP_CONFIG is set.
  copy_config starship/starship.toml "$CONFIG_HOME/starship.toml"
  generate_init_files

  print_backup_note
  printf '\nNushell ready. Run nu to start it.\n'
}

main "$@"
