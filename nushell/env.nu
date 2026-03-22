# env.nu
#
# Installed by:
# version = "0.111.0"
#
# Previously, environment variables were typically configured in `env.nu`.
# In general, most configuration can and should be performed in `config.nu`
# or one of the autoload directories.
#
# This file is generated for backwards compatibility for now.
# It is loaded before config.nu and login.nu
#
# See https://www.nushell.sh/book/configuration.html
#
# Also see `help config env` for more options.
#
# You can remove these comments if you want or leave
# them for future reference.
#change to vi mode
$env.config.edit_mode = 'vi'
$env.config.cursor_shape = {
    emacs: line
    vi_insert: line
    vi_normal: block
}
#autocomplete
$env.CARAPACE_BRIDGES = 'fish,bash' # optional
mkdir $"($nu.cache-dir)"
carapace _carapace nushell | save --force $"($nu.cache-dir)/carapace.nu"

# ${UserConfigDir}/nushell/config.nu
source $"($nu.cache-dir)/carapace.nu"

#accept autocomplete
$env.config.keybindings = ($env.config.keybindings | append {
    name: accept-autocomplete
    modifier: shift
    keycode: backtab
    mode: [vi_insert vi_normal]
    event: { send: historyhintcomplete }
})
$env.config = ($env.config | upsert completions {
  case_sensitive: false
  quick: true
  partial: true
  algorithm: "fuzzy"
})
