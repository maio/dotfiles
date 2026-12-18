# shellcheck shell=bash
# PATH for every bash, interactive or not. Sourced from the top of ~/.bashrc
# (ansible/tasks/shell.yml), before Ubuntu's ~/.bashrc returns early for
# non-interactive shells.

# Move a directory to the front of PATH, if it exists
_dotfiles_path_prepend() {
  [ -d "$1" ] || return 0
  PATH=":$PATH:"
  # Repeat: one pass leaves every second of adjacent duplicates (:a:a:)
  while [[ $PATH == *":$1:"* ]]; do
    PATH="${PATH//":$1:"/:}"
  done
  PATH="${PATH#:}"
  PATH="$1:${PATH%:}"
}

# Homebrew on Apple Silicon: /opt/homebrew/{bin,sbin}, HOMEBREW_PREFIX, MANPATH...
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Last one added wins. Homebrew goes ahead of /usr/local/bin, which may hold
# leftovers of an Intel Homebrew.
_dotfiles_path_prepend /usr/local/bin
_dotfiles_path_prepend /opt/homebrew/sbin
_dotfiles_path_prepend /opt/homebrew/bin
_dotfiles_path_prepend "$HOME/Projects/maiorepo/bin"
_dotfiles_path_prepend "$HOME/.local/bin"
_dotfiles_path_prepend "$HOME/bin"
_dotfiles_path_prepend /Applications/Emacs.app/Contents/MacOS
_dotfiles_path_prepend /opt/homebrew/opt/make/libexec/gnubin  # GNU make as make
_dotfiles_path_prepend "$HOME/.emacs.d/bin"                   # doom

unset -f _dotfiles_path_prepend
export PATH
