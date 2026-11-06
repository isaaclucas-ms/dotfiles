# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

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
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change the frequency the auto-updater is run (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line to set how old an update must be before it's applied, manually or via the auto-updater (in days).
# zstyle ':omz:update' cooldown 10

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
    git
    zsh-shift-select
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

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
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias pbcopt='wl-copy'
alias pbpaste='wl-paste'
alias vs="code && exit"
alias bluetoothON="sudo systemctl enable --now bluetooth"

alias wallpapers='echo "wave crystal blue stars swordgirl elise morgana"'
alias wave='hyprctl hyprpaper wallpaper "HDMI-A-1,/home/isaac/Downloads/wave.jpg"'
alias crystal='hyprctl hyprpaper wallpaper "HDMI-A-1,/home/isaac/Downloads/Goddess-Mode.png"'
alias blue='hyprctl hyprpaper wallpaper "HDMI-A-1,/mnt/backup-hd/my-antiquity-theme/dot-files/hypr/wallpapers/ruan-jia-ruan-jia-logo3.jpg"'
alias stars='hyprctl hyprpaper wallpaper "HDMI-A-1,/mnt/backup-hd/my-antiquity-theme/dot-files/hypr/wallpapers/oc_the_blackboard.png"'
alias elise='hyprctl hyprpaper wallpaper "HDMI-A-1,/mnt/backup-hd/my-antiquity-theme/dot-files/hypr/wallpapers/terence-cantal-elise.jpg"'
alias morgana='hyprctl hyprpaper wallpaper "HDMI-A-1,/mnt/backup-hd/my-antiquity-theme/dot-files/hypr/wallpapers/terence-cantal-spirit-blossom-morgana.jpg"'
alias swordgirl='hyprctl hyprpaper wallpaper "HDMI-A-1,/home/isaac/Downloads/swordgirl.jpg"'

# prompt: directory in teal, > in orange
PROMPT='%F{6}%~%f %F{3}>%f '

# history
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS

# completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select

export MYX_CLIENT_ID="820242f3b8654e74bd982cb47d372b6b"

export EDITOR="code --wait"
export VISUAL="code --wait"
# SLSsteam: Add wrapper to PATH
export PATH="$HOME/.local/share/SLSsteam/path:$PATH"


# Map Ctrl + Left/Right Arrows for moving between words
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# valid commands in your teal (ANSI 6)
ZSH_HIGHLIGHT_STYLES[command]='fg=6'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=6'
ZSH_HIGHLIGHT_STYLES[alias]='fg=6'
ZSH_HIGHLIGHT_STYLES[function]='fg=6'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=6'      # sudo, nohup, etc.

# things that don't exist / errors in red (ANSI 1)
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=1'

# options like -S or --needed in orange (ANSI 3)
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=3'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=3'
