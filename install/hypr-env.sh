#!/usr/bin/env bash
# Hyprland desktop: hypridle, hyprlock, DankMaterialShell, the ws7dock quickshell,
# and gtk-session-theme. Hyprland itself is assumed to be installed. Arch Linux only.

# shellcheck source=install/lib.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

install_hypr_packages() {
  log "Installing hypridle, hyprlock, DMS and the tools the config calls"
  # matugen: DMS generates its colors (and the GTK colors) with it.
  # brightnessctl, libnotify: hypridle. grim, slurp, swappy: screenshot.sh.
  # wireplumber (wpctl), playerctl, hyprpicker: binds.lua.
  install_packages \
    hypridle hyprlock xdg-desktop-portal-hyprland \
    dms-shell quickshell matugen adw-gtk-theme \
    brightnessctl libnotify grim slurp swappy wl-clipboard \
    wireplumber playerctl hyprpicker ttf-jetbrains-mono-nerd

  command_exists vicinae || warn "vicinae is not installed: install vicinae-bin from the AUR."
}

install_gtk_session_theme() {
  local desktop="$CONFIG_HOME/autostart/gtk-session-theme.desktop"

  install_bin gtk-session-theme/gtk-session-theme
  copy_config gtk-session-theme/gtk-session-theme.desktop "$desktop"
  # The entry needs an absolute path; point it at this user's ~/.local/bin.
  sed -i "s|^Exec=.*/gtk-session-theme |Exec=$BIN_DIR/gtk-session-theme |" "$desktop"
}

main() {
  init_installer "$@"
  [[ $PACKAGE_MANAGER == "pacman" ]] || die "hypr-env.sh only supports Arch Linux (pacman)."

  install_hypr_packages
  copy_config hypr "$CONFIG_HOME/hypr"
  copy_config quickshell "$CONFIG_HOME/quickshell"
  install_gtk_session_theme

  print_backup_note
  printf '\nHyprland environment ready. Log into a Hyprland session to use it.\n'
}

main "$@"
