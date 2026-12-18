# shellcheck shell=bash disable=SC1091  # sources system files
# Interactive bash settings. Sourced from the end of ~/.bashrc
# (ansible/tasks/shell.yml), after the distro's own prompt and completion.

# Nothing here is for scripts, bash -c or remote commands; Ubuntu's ~/.bashrc
# returns early for those, but a minimal or macOS one doesn't
case $- in
  *i*) ;;
  *) return ;;
esac

export CDPATH=".:$HOME:$HOME/Projects"

# bash-completion; Ubuntu's default ~/.bashrc loads it, minimal ones (e.g.
# sandboxes) don't. It also provides __git_ps1 for the prompt.
if [ -z "$BASH_COMPLETION_VERSINFO" ]; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -n "$HOMEBREW_PREFIX" ] && [ -f "$HOMEBREW_PREFIX/etc/bash_completion" ]; then
    . "$HOMEBREW_PREFIX/etc/bash_completion"
  fi
fi

# time, user@host (.sbx inside Docker sandboxes, which set SANDBOX_ID), cwd,
# git branch with dirty state
export PS1='\n\t \[\033[01;32m\]\u@\h${SANDBOX_ID+.sbx}:\[\033[01;34m\]\w\[\033[31m\]\[\e[91m\]$(GIT_PS1_SHOWDIRTYSTATE=1 __git_ps1 2>/dev/null)\[\e[00m\] \[\033[01;34m\]$\[\033[00m\] '

alias e='doom emacs -nw'

# Keep macOS metadata (._ files) out of tarballs
# http://superuser.com/questions/61185/why-do-i-get-files-like-foo-in-my-tarball-on-os-x
if [[ $OSTYPE == darwin* ]]; then
  alias tar='COPYFILE_DISABLE=1 tar'
fi

# Linux only (macOS has its own ssh agent), and not in sandboxes: they forward
# the host's ssh agent and keychain would replace it with an empty one
if [[ $OSTYPE == linux* ]] && [ -z "${SANDBOX_ID+x}" ] && command -v keychain >/dev/null; then
  eval "$(keychain --eval)"
fi

if command -v direnv >/dev/null; then
  eval "$(direnv hook bash)"
fi
