# General setup

export CLICOLOR=1;
export LSCOLORS=ExGxcxdxCxxxxxxxxxxxxx;
export HISTSIZE=10000
export HISTCONTROL=ignoreboth:erasedups
export BASH_SILENCE_DEPRECATION_WARNING=1

shopt -s histappend

if [[ `uname` = "Linux" ]]; then
    alias ls='ls --color=auto'
fi
alias l='ls'
alias ll='ls -lh'
alias la='ls -a'
alias d='cd ..'
alias u='cd -'

alias cdcase='cd `realpath .`'

alias setenv='source "$HOME/bin/setenv.sh"'

# Set terminal title based on SSH host

echo -ne "\033[22;0t"                     #Save Title on Stack
echo -ne "\033]0;${HOSTNAME}\007"         #Set New Title
trap 'echo -ne "\033[23;0t"'  EXIT

# Locale setup

export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

# Colors

function color_hex_to_esc()
{
    printf "2;%d;%d;%d\n" 0x${1:1:2} 0x${1:3:2} 0x${1:5:2}
}

export COLOR_RED="#E06C75"
export COLOR_GREEN="#98C379"
export COLOR_YELLOW="#E5C07B"
export COLOR_BLUE="#61AFEF"
export COLOR_MAGENTA="#C678DD"
export COLOR_CYAN="#56B6C2"

export COLOR_DIM_RED="#B2574B"
export COLOR_DIM_GREEN="#78A557"
export COLOR_DIM_YELLOW="#CA9B6E"
export COLOR_DIM_BLUE="#518BBB"
export COLOR_DIM_MAGENTA="#976CA5"
export COLOR_DIM_CYAN="#46919A"

export COLOR_FG="#feffff"
export COLOR_DIM_FG="#ddeeee"
export COLOR_BG="#1c1c1c"
export COLOR_DIM_BG="#2c2c2c"

export COLOR_RED_ESC=`color_hex_to_esc $COLOR_RED`
export COLOR_GREEN_ESC=`color_hex_to_esc $COLOR_GREEN`
export COLOR_YELLOW_ESC=`color_hex_to_esc $COLOR_YELLOW`
export COLOR_BLUE_ESC=`color_hex_to_esc $COLOR_BLUE`
export COLOR_MAGENTA_ESC=`color_hex_to_esc $COLOR_MAGENTA`
export COLOR_CYAN_ESC=`color_hex_to_esc $COLOR_CYAN`

export COLOR_DIM_RED_ESC=`color_hex_to_esc $COLOR_DIM_RED`
export COLOR_DIM_GREEN_ESC=`color_hex_to_esc $COLOR_DIM_GREEN`
export COLOR_DIM_YELLOW_ESC=`color_hex_to_esc $COLOR_DIM_YELLOW`
export COLOR_DIM_BLUE_ESC=`color_hex_to_esc $COLOR_DIM_BLUE`
export COLOR_DIM_MAGENTA_ESC=`color_hex_to_esc $COLOR_DIM_MAGENTA`
export COLOR_DIM_CYAN_ESC=`color_hex_to_esc $COLOR_DIM_CYAN`

export BAT_THEME=TwoDark

# Prompt setup

function pwb {
    git rev-parse --abbrev-ref HEAD 2>/dev/null
}

function shortpath()
{
    if [[ $1 = '~' ]]; then
        echo $1
    else
        dir=$1
        if [[ ${1:0:1} = '~' ]]; then
            first="${1%%/*}/"
            dir="/${1#*/}"
        elif [[ ${1:0:1} = '/' ]]; then
            first='/'
        else
            first=''
        fi
        dir=${dir%/*}
        last=${1##*/}
        res=$(for i in ${dir//\// } ; do echo -n "${i:0:1}…/" ; done)
        echo "$first$res$last"
    fi
}

function shortdir()
{
    IFS='/'
    parts=($1)
    if [[ ${#parts[@]} -gt 2 ]]; then
        echo "…/${parts[${#parts[@]} - 1]}"
    else
        echo "$1"
    fi
}

function prompter() {
    # User color
    if [[ $(id -u) -eq 0 ]]; then
        usercolor="\[\033[00;35m\]"
    else
        usercolor="\[\033[00;32m\]"
    fi
    if [[ $COLUMNS -lt 79 ]]; then
        # Make a short prompt
        pt=$(shortpath `dirs`)
        export PS1="\n$usercolor\u \[\033[01;34m\]$pt\n\[\033[01;30m\]\$\[\033[00m\] "
    else
        # Git branch
        br=`pwb`
        if [[ ! -z $br ]]; then
            if [[ ${#br} -gt 40 ]]; then
                br=$(shortpath $br)
            fi
            if [[ ${#br} -gt 40 ]]; then
                br="${br:0:39}…"
            fi
            br="\[\033[00;36m\] ⎇ $br"
        fi
        # Python virtualenv
        if [[ -n $VIRTUAL_ENV ]]; then
            venvroot=`dirname $VIRTUAL_ENV`
            if [[ "$PWD/" = "$venvroot/"* ]]; then
                venvroot=`basename $venvroot`
                venvroot="\[\033[00;33m\] venv";
            else
                venvroot=`basename $venvroot`
                venvroot="\[\033[00;31m\] venv:${venvroot:0:32}";
            fi
        else
            venvroot=""
        fi
        # Make it so!
        export PS1="\n$usercolor\u@\h \[\033[01;34m\]\w$br$venvroot\n\[\033[01;30m\]\$\[\033[00m\] "
    fi
}

function chunky_prompter() {
    if [[ $? -eq 0 ]]; then
        promptchar="\[\033[38;${COLOR_GREEN_ESC}m\]❯\[\033[0m\]"
    else
        promptchar="\[\033[38;${COLOR_RED_ESC}m\]❯\[\033[0m\]"
    fi
    prompt="\n"
    len=2
    #fg="5;234"
    fg="5;231"

    # User+host
    userhost=$USER
    if [[ -z $TMUX ]]; then
        userhost="$userhost@`hostname -s`"
    fi
    len=$((len + ${#userhost} + 5))

    # Directory
    dir=`dirs`
    len=$((len + ${#dir} + 5))

    # Git branch
    gitbr=" `pwb`"
    isnotgit=$?
    len=$((len + ${#gitbr} + 4))

    # Python virtualenv
    if [[ -n $VIRTUAL_ENV ]]; then
        venvroot=`dirname $VIRTUAL_ENV`
        venvname=" `basename $venvroot`"
        len=$((len + ${#venvname} + 4))
    else
        venvname=""
    fi

    # Do our best to shorten the prompt, as needed
    if [[ $len -gt $COLUMNS && -n $venvname ]]; then
        len=$((len - ${#venvname}))
        venvname=""
    fi

    if [[ $len -gt $COLUMNS && -n $gitbr ]]; then
        len=$((len - ${#gitbr}))
        gitbr=" `shortdir $gitbr`"
        len=$((len + ${#gitbr}))
        if [[ $len -gt $COLUMNS ]]; then
            len=$((len - ${#gitbr}))
            gitbr=" ${gitbr:0:18}…"
            len=$((len + ${#gitbr}))
        fi
        if [[ $len -gt $COLUMNS ]]; then
            len=$((len - ${#gitbr}))
            gitbr=""
        fi
    fi

    if [[ $len -gt $COLUMNS ]]; then
        dir=`shortdir $dir`
    fi

    # User+host
    if [[ `uname` = "Darwin" ]]; then
        usericon=""
    else
        usericon="󰻀"
    fi
    if [[ $(id -u) -eq 0 ]]; then
        bg=$COLOR_DIM_MAGENTA_ESC
    else
        bg=$COLOR_DIM_GREEN_ESC
    fi
    prompt="${prompt}\[\033[38;${bg}m\]\[\033[48;${bg}m\]\[\033[38;${fg}m\]$usericon $userhost\[\033[38;${bg}m\]"
    prompt="${prompt}"

    # Directory
    bg=$COLOR_DIM_BLUE_ESC
    prompt="${prompt}\[\033[48;${bg}m\] \[\033[38;${fg}m\] ${dir}\033[38;${bg}m\]"

    # Git branch
    if [[ $isnotgit -eq 0 ]]; then
        bg=$COLOR_DIM_CYAN_ESC
        prompt="${prompt}\[\033[48;${bg}m\] \[\033[38;${fg}m\]${gitbr}\033[38;${bg}m\]"
    fi

    # Python virtualenv
    if [[ -n $VIRTUAL_ENV ]]; then
        if [[ "$PWD/" = "$venvroot/"* ]]; then
            bg=$COLOR_DIM_YELLOW_ESC
        else
            bg=$COLOR_DIM_RED_ESC
        fi
        prompt="${prompt}\[\033[48;${bg}m\] \[\033[38;${fg}m\]󱔎${venvname}\033[38;${bg}m\]"
    fi

    if [[ $COLUMNS -lt 40 ]]; then
        prompt="\n${promptchar} "
    else
        prompt="${prompt} \[\033[0m\]\[\033[38;${bg}m\] \[\033[0m\]\n${promptchar} "
    fi

    # Make it so!
    export PS1=$prompt
}

PROMPT_COMMAND=chunky_prompter

# Virtualenv setup
alias venv='source venv/bin/activate 2> /dev/null || source venv3/bin/activate 2> /dev/null || source .venv/bin/activate 2> /dev/null || source .venv3/bin/activate'
export VIRTUAL_ENV_DISABLE_PROMPT=1
if [[ -n $VIRTUAL_ENV ]]; then
    if [[ `which python` != "$VIRTUAL_ENV"* ]]; then
        unset VIRTUAL_ENV
    fi
fi
alias pytags='ctags -R --languages=python . $(python -c "import sys;print(\" \".join(p for p in reversed(sys.path) if p and not p.endswith(\".zip\")))")'

# Sublime text setup

if [[ -d "/Applications/Sublime Text.app/Contents/SharedSupport/bin" && ":$PATH:" != *":/Applications/Sublime Text.app/Contents/SharedSupport/bin:"* ]]; then
    PATH="/Applications/Sublime Text.app/Contents/SharedSupport/bin":$PATH
fi

# nvim setup
if which nvim > /dev/null 2>&1; then
    alias vim=nvim
fi

# Git setup

alias gc='git commit'
alias gd='git diff'
alias gf='git fetch'
alias gg='git grep -n'
#alias gl='git --no-pager log -3'
alias gs='git status'
alias gp='git pull --ff-only'
alias ga='git add -u;git status'
alias gt='git checkout'
alias git-cleanup='git remote prune origin;git branch -v|grep "\[gone\]"|cut -d" " -f3|xargs git branch -D'

function gl() {
    git --no-pager log --max-count ${1-3}
}

if [[ -d "/usr/local/git/bin" && ":$PATH:" != *":/usr/local/git/bin:"* ]]; then
    PATH="/usr/local/git/bin":$PATH
fi

if [ -f ~/.git-completion.bash ]; then
    . ~/.git-completion.bash
fi

function path_insert() {
    if [[ -d "$1" ]]; then
        # Delete path by parts so we can never accidentally remove sub paths
        if [ "$PATH" == "$1" ] ; then PATH="" ; fi
        PATH=${PATH//":$1:"/":"} # delete any instances in the middle
        PATH=${PATH/#"$1:"/} # delete any instance at the beginning
        PATH=${PATH/%":$1"/} # delete any instance in the at the end
        PATH="$1":$PATH # insert the path at the beginning
    fi
}

# FZF setup
export FZF_DEFAULT_OPTS="--color=fg:-1,fg+:$COLOR_YELLOW,bg:-1,bg+:-1,hl:$COLOR_DIM_GREEN,hl+:$COLOR_GREEN,info:$COLOR_DIM_CYAN,marker:$COLOR_DIM_MAGENTA,prompt:$COLOR_DIM_GREEN,spinner:$COLOR_RED,pointer:$COLOR_MAGENTA,header:-1,border:$COLOR_DIM_BG --border='top' --preview-window='border-rounded' --prompt='❯ ' --marker='>' --pointer='◆' --separator='─' --gutter=' ' --scrollbar='│' --cycle --bind=ctrl-t:toggle-track"
export FZF_ANSI_OPTS="--color=bg+:$COLOR_DIM_BG"

# PIAS -- Play It Again Sam!
alias pias='eval $(cat ~/.dotfiles/pias/* | fzf --border-label="Select command to eval" --border=top --no-sort)'

# Pyenv setup
if [ -z "$PYENV_INITIALIZED" ] && command -v pyenv >/dev/null 2>&1; then
  export PYENV_INITIALIZED=1
  eval "$(pyenv init -)"
fi

# Pipenv setup
export PIPENV_VENV_IN_PROJECT=1

# Go setup
export GOPATH=$HOME/Projects/go
path_insert "$GOPATH/bin"

# Poetry setup
path_insert "$HOME/.poetry/bin"

# Pipx setup
path_insert "$HOME/.local/bin"

# Brew setup
path_insert "/usr/local/sbin"
path_insert "/opt/homebrew/bin"

# Home bin setup
path_insert "$HOME/bin"

# Java setup
if [[ -d "/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home" ]]; then
    export JAVA_HOME="/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home"
    path_insert "$JAVA_HOME/bin"
fi

if [[ -d "$HOME/.sdkman/candidates/java" ]]; then
    export JAVA_HOME="$HOME/.sdkman/candidates/java/current"
    path_insert "$JAVA_HOME/bin"
fi

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# Rust setup
if [[ -f "$HOME/.cargo/env" && ":$PATH:" != *"/Users/jimorie/.cargo/bin"* ]]; then
    source "$HOME/.cargo/env"
fi

# VCC setup
alias gr=git-review-picker.sh
alias livehack='find . -name '\''*.py'\'' -exec mv -v '\''{}c'\'' '\''{}c.orig'\'' \;'
alias liveunhack='find . -name '\''*.py'\'' -exec mv -v '\''{}c.orig'\'' '\''{}c'\'' \;'

export GERRIT_HTTP=https://gerrit.volvocars.biz

# hatch setup
if which hatch > /dev/null 2>&1; then
    function henv () {
        source `hatch env find $@`/bin/activate 2> /dev/null
    }
fi

# TokenUpdater
path_insert "$HOME/.local/TokenUpdater"

# Copilot setup
if which copilot > /dev/null 2>&1; then
    export COPILOT_ALLOW_ALL=true
fi

# Search shared history without importing it into this shell's history list.
if [[ $- == *i* ]] && (( BASH_VERSINFO[0] >= 4 )) && command -v fzf >/dev/null 2>&1; then
    function shared_history_search() {
        [[ -f ${HISTFILE:-} ]] || return
        local selected marker="__shared_history_${BASHPID}_${RANDOM}__"
        selected=$(
            builtin history -c
            HISTTIMEFORMAT=$marker
            builtin history -r || exit
            builtin history |
                awk -v marker="$marker" '
                    match($0, /^[[:space:]]*[0-9]+[* ]+/) &&
                        substr($0, RLENGTH + 1, length(marker)) == marker {
                        if (count) entries[count] = entry
                        entry = substr($0, RLENGTH + length(marker) + 1)
                        count++
                        next
                    }
                    count { entry = entry "\n" $0 }
                    END {
                        if (count) entries[count] = entry
                        for (i = count; i > 0; i--) {
                            if (!seen[entries[i]]++) printf "%s%c", entries[i], 0
                        }
                    }
                ' |
                fzf --read0 --no-sort --query "$READLINE_LINE"
        ) || return
        [[ -n $selected ]] || return
        READLINE_LINE=$selected
        READLINE_POINT=${#READLINE_LINE}
    }

    bind -x '"\C-r": shared_history_search'
    PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }history -a"
fi
