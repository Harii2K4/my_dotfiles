# If you come from bash you might have to change your $PATH.
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH"
NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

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

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(zsh-autosuggestions  tmux tldr  git extract  history colorize  ngrok bun npm pip timer)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8
export EDITOR='nvim'
export VISUAL='nvim'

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
alias python=python3.12
alias cat=ccat
if [[ -o interactive && -z "$TMUX" ]]; then
  fastfetch
fi


#colorize settings
ZSH_COLORIZE_TOOL=chroma
ZSH_COLORIZE_CHROMA_FORMATTER=terminal256

#timer format
TIMER_PRECISION=3

#auto-suggestion settings
##### Autosuggestions #####

# Strategy order
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
#ollma gpu maybe
export OLLAMA_VULKAN=1

# Performance tuning
HISTSIZE=5000
SAVEHIST=5000
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
#remaps
# Navigation
bindkey "^[h" backward-char         # Alt+h
bindkey "^[l" forward-char          # Alt+l
bindkey "^[j" down-line-or-history  # Alt+j
bindkey "^[k" up-line-or-history    # Alt+k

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
  cd - || return
  zle reset-prompt
}
zle -N cd_prev_dir
bindkey "^[p" cd_prev_dir   # Alt+p
#fzf find files and dir without tmux
fzf-cd() {
  local target

  target=$(fd . ~  --type d --type f --hidden --exclude .git 2>/dev/null | \
    fzf --preview '
      if [ -d {} ]; then
        tree -C {} | head -200
      else
        bat --style=numbers --color=always --line-range :200 {}
      fi
    ' \
    --preview-window=right:40%)

  [[ -z "$target" ]] && return

  # If it's a file → go to its directory
  if [[ -f "$target" ]]; then
    target=$(dirname "$target")
  fi

    cd "$target"
    zle reset-prompt
}
zle -N fzf-cd
bindkey '^[f' fzf-cd
# Optional: nicer color
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=242'


export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

DISABLE_AUTO_TITLE=true
