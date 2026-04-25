# If you come from bash you might have to change your $PATH.
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:/opt/nvim/bin:/opt/code/bin:$PATH"
#completion nvm
export NVM_DIR="$HOME/.nvm"
__nvm_default_node_bin() {
  local default_alias
  local -a candidates installed_bins

  if [[ -r "$NVM_DIR/alias/default" ]]; then
    IFS= read -r default_alias < "$NVM_DIR/alias/default"
    default_alias="${default_alias%%[[:space:]]*}"
  fi

  if [[ -n "$default_alias" ]]; then
    if [[ -d "$NVM_DIR/versions/node/${default_alias}/bin" ]]; then
      print -r -- "$NVM_DIR/versions/node/${default_alias}/bin"
      return
    fi

    candidates=($NVM_DIR/versions/node/v${default_alias}*/bin(N))
    if (( ${#candidates} )); then
      print -r -- "${candidates[-1]}"
      return
    fi
  fi

  installed_bins=($NVM_DIR/versions/node/*/bin(N))
  if (( ${#installed_bins} )); then
    print -r -- "${installed_bins[-1]}"
  fi
}

__nvm_set_default_node_path() {
  local node_bin
  node_bin="$(__nvm_default_node_bin)"

  if [[ -n "$node_bin" ]]; then
    path=("$node_bin" ${path:#$node_bin})
    export PATH
  fi
}

__nvm_set_default_node_path



lazy_load_nvm() {
  unfunction nvm node npm npx pnpm yarn corepack 2>/dev/null
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}

nvm() {
  lazy_load_nvm
  nvm "$@"
}

node() {
  lazy_load_nvm
  command node "$@"
}

npm() {
  lazy_load_nvm
  command npm "$@"
}

npx() {
  lazy_load_nvm
  command npx "$@"
}

pnpm() {
  lazy_load_nvm
  command pnpm "$@"
}

yarn() {
  lazy_load_nvm
  command yarn "$@"
}

corepack() {
  lazy_load_nvm
  command corepack "$@"
}


# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"
#variables
export BROWSER=brave
# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"


# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
zstyle ':omz:update' frequency 15

# Uncomment the following line if pasting URLs and other text is messed up.
DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
 ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
HIST_STAMPS="dd.mm.yyyy"
# UI tweaks
# fzf UI tweaks (cleaner than what you had)
zstyle ':fzf-tab:*' fzf-flags --height=60% --layout=reverse --border --info=inline
# Switch groups (this one is actually useful now)
# zstyle ':fzf-tab:*' switch-group ',' '.'

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder
# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(fzf-tab zsh-autosuggestions  extract  ngrok bun npm pip timer)
# plugins=(zsh-autosuggestions  tmux tldr  git extract  history colorize  ngrok bun npm pip timer)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

export CARAPACE_BRIDGES='bash,fish'
source <(carapace _carapace)
# You may need to manually set your language environment
# export LANG=en_US.UTF-8
export EDITOR='nvim'
export VISUAL='nvim'
export ENHANCE_THEME=tokyo_night
export BAT_THEME=tokyonight_night
# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

#fastfetch addition
if [[ -o interactive && -z "$TMUX" ]]; then
fastfetch
fi

#Aliases
alias python=python3.12
alias q=exit
alias fd=fdfind
alias bat=batcat
alias t=tmux
alias z=__zoxide_z
alias n="nvim ."

#github cli
alias ghrp='gh repo create --source=. --private --remote=origin --push'



#eza aliases
alias ls='eza --icons --group-directories-first'
alias la='eza --icons --group-directories-first -a'
alias ll='eza -lh --git --icons --modified --group-directories-first --total-size'
alias lla='eza -lah --git --icons --modified --group-directories-first --total-size'
alias lt='eza --tree --git --icons --level=2'


#timer format
TIMER_PRECISION=3
#to display timer in the next line
__timer_display_timer_precmd() {
  if [ -n "${__timer_cmd_start_time}" ]; then
    local cmd_end_time=$(__timer_current_time)
    local tdiff=$((cmd_end_time - __timer_cmd_start_time))
    unset __timer_cmd_start_time
    if [[ -z "${TIMER_THRESHOLD}" || ${tdiff} -ge "${TIMER_THRESHOLD}" ]]; then
      local last_cmd="${history[$((HISTCMD - 1))]%% *}"
      if [[ "$last_cmd" != clear ]]; then
        local tdiffstr padding_width timer_prefix
        tdiffstr=$(__timer_format_duration ${tdiff})
        tdiffstr=${tdiffstr#/}
        timer_prefix='⏱ took '
        padding_width=$(( COLUMNS - ${#tdiffstr} - ${#timer_prefix} - 1 ))
        (( padding_width < 1 )) && padding_width=1
printf '%*s%s%s\n' ${padding_width} '' "${timer_prefix}" "${tdiffstr}"
      fi
    fi
  fi
}


#auto-suggestion settings

# Strategy order
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# Performance tuning
HISTSIZE=5000
SAVEHIST=5000
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

# nicer color
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=242'

#remaps

# Navigation
# Enable vi mode
bindkey -v

# Faster mode switching
KEYTIMEOUT=1

# Change cursor shape based on mode
function zle-keymap-select {
  if [[ $KEYMAP == vicmd ]]; then
    echo -ne '\e[1 q'   # block cursor (NORMAL mode)
  else
    echo -ne '\e[5 q'   # beam cursor (INSERT mode)
  fi
}
zle -N zle-keymap-select

# Ensure correct cursor on startup
function zle-line-init {
  echo -ne '\e[5 q'     # start in insert mode → beam
}
zle -N zle-line-init

zstyle ':fzf-tab:*' fzf-flags \
--color=fg:#c0caf5,bg:-1,hl:#bb9af7,fg+:#e0af68,bg+:#1a1b26,hl+:#7dcfff,info:#7aa2f7,prompt:#e0af68,pointer:#e0af68,marker:#9ece6a,spinner:#9ece6a,header:#565f89,border:#3A6BCE,label:#e0af68 \
--border=rounded

#cli tools:
export FZF_DEFAULT_OPTS="--color=fg:#c0caf5,bg:-1,hl:#bb9af7,fg+:#e0af68,bg+:#1a1b26,hl+:#7dcfff,info:#7aa2f7,prompt:#e0af68,pointer:#e0af68,marker:#9ece6a,spinner:#9ece6a,header:#565f89,border:#3A6BCE,label:#e0af68 --border=rounded"
#adding the completions ctrl+t
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_COMMAND="fdfind --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fdfind --type=d --hidden --strip-cwd-prefix --exclude .git"

# preview for ctrl+t
show_file_or_dir_preview="if [ -d {} ]; then eza --tree --color=always {} | head -200; else batcat -n --color=always --line-range :500 {}; fi"

export FZF_CTRL_T_OPTS="--preview '$show_file_or_dir_preview'"

# Search files/dirs from ~ with Alt+F
fzf-home-widget() {
  local selected
  selected=$(fdfind --hidden --exclude .git . ~ | \
    fzf --preview "$show_file_or_dir_preview" \
        --prompt "~ › ")
  if [[ -n "$selected" ]]; then
    LBUFFER="${LBUFFER}${selected}"
    zle redisplay
  fi
}
zle -N fzf-home-widget
bindkey '^[f' fzf-home-widget

#remaps
# to run ls
bindkey -s "^[s" "ls\n"

# Alt+m: Opens the man page for the command you are currently typing
autoload -Uz run-help
alias help=run-help
bindkey "^[m" run-help

# Accept with Shift+Tab
bindkey '^[[Z' autosuggest-accept

# Bind Alt+l to clear the screen
bindkey '^[c' clear-screen

#Bind Alt+p to go back to previous directory
function cd_prev_dir() {
  z - || return
  zle reset-prompt
}
zle -N cd_prev_dir
bindkey "^[p" cd_prev_dir   # Alt+p

#worktrees
#worktrees
cwt() {
  local project_root
  local project_name
  local target_dir

  project_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
    echo "cwt: not inside a git repository"
    return 1
  }

  project_name=$(basename "$project_root")
  target_dir="$HOME/worktrees/${project_name}_wts"

  if [[ -d "$target_dir" ]]; then
    echo "cwt: directory already exists at $target_dir"
  else
    mkdir -p "$target_dir" || {
      echo "cwt: failed to create $target_dir"
      return 1
    }
    echo "cwt: created $target_dir"
  fi

  echo "$target_dir"
}

dwt() {
  local project_root
  local project_name
  local target_dir

  project_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
    echo "dwt: not inside a git repository"
    return 1
  }

  project_name=$(basename "$project_root")
  target_dir="$HOME/worktrees/${project_name}_wts"

  if [[ ! -d "$target_dir" ]]; then
    echo "dwt: directory does not exist at $target_dir"
    return 1
  fi

  rm -rf "$target_dir" || {
    echo "dwt: failed to delete $target_dir"
    return 1
  }

  echo "dwt: deleted $target_dir"
}


#github cli commands
#clone the repo
# ghrc() {
#   local repo
#   repo=$(gh repo list --json nameWithOwner,visibility,description \
#     -q '.[] | [.nameWithOwner, .visibility] | @tsv' | \
#     column -t -s $'\t' | \
#     fzf --preview $'gh repo view {1} --json description -q .description' \
#         --preview-window=right:40%:wrap | \
#     awk '{print $1}')
#   if [[ -z "$repo" ]]; then
#     echo "No repo chosen"
#     return 1
#   fi
#   gh repo clone "$repo"
# }
ghrc() {
  local repo
  repo=$(gh repo list --limit 100 --json nameWithOwner,visibility,description \
    -q '.[] | [.nameWithOwner, .visibility ] | @tsv' | \
    column -t -s $'\t' | \
    fzf --preview $'gh repo view {1}' \
        --preview-window=right:50%:wrap | \
    awk '{print $1}')
  if [[ -z "$repo" ]]; then
    echo "No repo chosen"
    return 1
  fi
  gh repo clone "$repo"
}

#atuin
. "$HOME/.atuin/bin/env"
#fzf

eval "$(atuin init zsh)"
#for the autin history wierdness
bindkey -M vicmd -r k
bindkey -M vicmd k up-line-or-history

#zoxide
eval "$(zoxide init zsh)"


# opencode
export PATH=/home/zoraonice/.opencode/bin:$PATH

