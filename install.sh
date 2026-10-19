#!/usr/bin/env bash
# Runs one or more of the installers in install/.

set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<EOF
Usage: ${0##*/} [--pm apt|pacman|dnf] <dev|nvim|nu|hypr|all>...

  dev    zsh, Oh My Zsh, CLI tools, tmux, yazi, lazygit, herdr, terminals
  nvim   Neovim, my_nvim_config, python/node/cargo/tree-sitter for Mason
  nu     Nushell and starship
  hypr   hypridle, hyprlock, DMS, gtk-session-theme (Arch only)
  all    dev, nvim, nu, then hypr

Each installer can also be run on its own, e.g. install/nvim.sh.
Configs are copied into ~/.config (not symlinked); overwritten files are
backed up under ~/.local/state/dotfiles-backup/.
EOF
}

main() {
  local pm="" target
  local -a targets=()

  while (( $# > 0 )); do
    case "$1" in
      --pm)
        (( $# >= 2 )) || { usage >&2; exit 1; }
        pm="$2"
        shift 2
        ;;
      -h|--help) usage; exit 0 ;;
      all) targets+=(dev nvim nu hypr); shift ;;
      dev|nvim|nu|hypr) targets+=("$1"); shift ;;
      *) printf 'Unknown argument: %s\n\n' "$1" >&2; usage >&2; exit 1 ;;
    esac
  done
  (( ${#targets[@]} > 0 )) || { usage >&2; exit 1; }

  for target in "${targets[@]}"; do
    [[ $target == hypr ]] && target=hypr-env
    bash "$SCRIPT_DIR/install/$target.sh" ${pm:+"$pm"}
  done
}

main "$@"
