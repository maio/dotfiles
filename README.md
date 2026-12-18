# maio's dotfiles

## Install

Supported: Ubuntu (and Debian in Docker sandboxes) and Apple Silicon macOS.

```sh
make init                  # git identity and settings
make install-linux         # or install-osx: symlinks for inputrc, herdr, ghostty
make -C linux install      # or -C osx: fonts and OS settings, then the playbook below
make -C ansible install-dev  # optional: node, imagemagick, JDK
```

The shell settings are for bash. macOS starts zsh by default; switch your
login shell to Homebrew's bash once the playbook has installed it:

```sh
echo /opt/homebrew/bin/bash | sudo tee -a /etc/shells
chsh -s /opt/homebrew/bin/bash
```

`ansible/Makefile` installs Ansible itself (apt, or Homebrew which it also
installs), asks for the sudo password only when sudo needs one, and runs
`ansible/playbook.yml` locally:

| make target   | playbook tags              |
|---------------|----------------------------|
| `install`     | shell, ssh, cli, emacs     |
| `install-dev` | dev                        |
| `lint`        | syntax check, ansible-lint, shellcheck |

## Layout

- `ansible/playbook.yml`: one play for localhost; `tasks/<group>.yml` per tag,
  package lists per OS in `vars/Debian.yml` and `vars/Darwin.yml`.
- `shell/bash/`: bash settings. `~/.bashrc` sources `path.bash` at the top
  (PATH for every shell) and `interactive.bash` at the end (prompt,
  completion, aliases, keychain, direnv). Edit these files instead of
  `~/.bashrc`; changes apply to new shells without rerunning the playbook.
- `emacs/doom/`: Doom Emacs config, linked to `~/.doom.d`. Doom itself is
  pinned by `doom_version` in `ansible/playbook.yml`; bump it to upgrade.
  `doom sync` runs when the pin or the config changes.
