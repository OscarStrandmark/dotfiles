# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# Eternal bash history.
export HISTFILESIZE=
export HISTSIZE=
export HISTTIMEFORMAT="[%F %T] "
export HISTFILE=~/.bash_eternal_history
PROMPT_COMMAND="history -a; $PROMPT_COMMAND"

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

__git_branch() {
    git rev-parse --abbrev-ref HEAD 2>/dev/null | tr -d '[:space:]' | sed 's/.*/& /'
}
PROMPT_DIRTRIM=2
PS1='\[\033[0;36m\]\u:\[\033[01;34m\]\w\[\033[0;33m\] $(__git_branch)\[\033[00m\]\$_ '

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

#PATH
export PATH="$PATH:/opt/nvim-linux-x86_64/bin"
export PATH="$PATH:$HOME/bin"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
export PATH="$HOME/.local/bin:$PATH"

# Reset Kitty per-window colors on each prompt. Kitty keeps color state
# per window, so a suspended/killed full-screen app (e.g. nvim) can leave a
# tab/split stuck on the wrong colorscheme. OSC 104/110/111/112 reset the
# palette/fg/bg/cursor to the kitty.conf defaults without clearing the screen.
if [ "$TERM" = "xterm-kitty" ]; then
    __kitty_reset_colors() {
        printf '\033]104\007\033]110\007\033]111\007\033]112\007'
    }
    case "$PROMPT_COMMAND" in
        *__kitty_reset_colors*) ;;
        *) PROMPT_COMMAND="__kitty_reset_colors; ${PROMPT_COMMAND}" ;;
    esac
fi
