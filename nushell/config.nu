# #config.nu
# Installed by:
# version = "0.111.0"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings,
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R

def --env prev-dir [] {
    cd -
}

def --env fzf-cd [] {
    let target = (
        ^fd . --type d --type f --hidden --exclude .git e>| ignore
        | ^fzf --preview 'if [ -d {} ]; then tree -C {} | head -200; else bat --style=numbers --color=always --line-range :200 {}; fi' --preview-window 'right:40%'
        | str trim
    )

    if ($target | is-empty) {
        return
    }

    let resolved = if (($target | path type) == 'file') {
        $target | path dirname
    } else {
        $target
    }

    cd $resolved
}

def man-current [] {
    let line = (commandline)
    let cmd = ($line | split row ' ' | get 0? | default '')

    if ($cmd | is-empty) {
        return
    }

    commandline edit --replace ""
    ^man $cmd
}
def fzf-cda [] {
    let target = (
        fd . ~ --type d --hidden --exclude .git
        | lines
        | to text
        | fzf --multi --ansi --preview '
            if [ -d {} ]; then
              tree -C {} | head -200
            else
              bat --style=numbers --color=always --line-range :200 {}
            fi
          ' --preview-window=right:40%
    )

    if ($target | is-empty) { return }
    cd $target
}

$env.config.keybindings = ($env.config.keybindings | append [
    {
        name: run-ls
        modifier: alt
        keycode: char_s
        mode: [vi_insert vi_normal]
        event: { send: executehostcommand cmd: "ls" }
    }
    {
        name: open-man-for-current-command
        modifier: alt
        keycode: char_m
        mode: [vi_insert vi_normal]
        event: { send: executehostcommand cmd: "man-current" }
    }
    {
        name: clear-screen
        modifier: alt
        keycode: char_c
        mode: [vi_insert vi_normal]
        event: { send: executehostcommand cmd: "clear" }
    }
    {
        name: previous-directory
        modifier: alt
        keycode: char_p
        mode: [vi_insert vi_normal]
        event: { send: executehostcommand cmd: "prev-dir" }
    }
    {
        name: fzf-cd
        modifier: alt
        keycode: char_f
        mode: [vi_insert vi_normal]
        event: { send: executehostcommand cmd: "fzf-cd" }
    }
])

##aliases
#eza
alias zs = eza --icons --group-directories-first
alias za = eza --icons --group-directories-first -a
alias zl = eza -lh --git --icons --modified --group-directories-first --total-size
alias zla = eza -lah --git --icons --modified --group-directories-first --total-size
alias zt = eza --tree --git --icons --level=2
alias python = /usr/bin/python3.12
alias python3 = /usr/bin/python3.12
alias pip = /usr/bin/python3.12 -m pip

#general
alias q = exit
alias ff = fzf-cda

#atuin
source ~/.local/share/atuin/init.nu
#starship
mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")
#carapace
source ~/.cache/nushell/carapace.nu
