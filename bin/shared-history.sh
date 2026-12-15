# Search shared history without importing it into this shell's history list.
if [[ $- == *i* ]] && (( BASH_VERSINFO[0] >= 4 )) &&
    command -v fzf >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1 &&
    [[ -r "$HOME/.dotfiles/bin/shared-history-reader.py" ]]; then
    function shared_history_search() {
        [[ -f ${HISTFILE:-} ]] || return
        local selected
        selected=$(
            python3 -S "$HOME/.dotfiles/bin/shared-history-reader.py" "$HISTFILE" |
                SHARED_HISTORY_FILE="$HISTFILE" \
                SHARED_HISTORY_READER="$HOME/.dotfiles/bin/shared-history-reader.py" \
                fzf --read0 --exact --no-sort --query "$READLINE_LINE" \
                    --border=top --border-label=" Ctrl-R: load full history " \
                    --bind='ctrl-r:reload(python3 -S "$SHARED_HISTORY_READER" "$SHARED_HISTORY_FILE" 0)+change-border-label( Full history )'
        ) || return
        [[ -n $selected ]] || return
        READLINE_LINE=$selected
        READLINE_POINT=${#READLINE_LINE}
    }

    bind -x '"\C-r": shared_history_search'
    PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }history -a"
fi
