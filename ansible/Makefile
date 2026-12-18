OS := $(shell uname)

ifeq ($(OS),Darwin)
	ANSIBLE_BIN := /opt/homebrew/bin/ansible-playbook
	# The Homebrew installer can't change the calling shell's PATH; on a fresh
	# Mac make and ansible (brew, npm) must still find Homebrew's tools
	export PATH := /opt/homebrew/bin:/opt/homebrew/sbin:$(PATH)
else
	# Linux
	ANSIBLE_BIN := /usr/bin/ansible-playbook
endif

# Ubuntu's default sudo-rs rewrites the password prompt so ansible never
# recognizes it; use classic sudo when it's installed alongside
ifneq ($(wildcard /usr/bin/sudo.ws),)
	BECOME_EXE := -e ansible_become_exe=sudo.ws
endif

# Ask for the sudo password unless sudo works without one (e.g. in sandboxes).
# Deferred (=) so only targets that run the playbook probe sudo.
ASK_BECOME_PASS = $(if $(shell sudo -k -n true 2>/dev/null && echo yes),,--ask-become-pass)

PLAYBOOK = $(ANSIBLE_BIN) $(ASK_BECOME_PASS) $(BECOME_EXE) playbook.yml

ANSIBLE_LINT ?= ansible-lint
SHELLCHECK ?= shellcheck

# Groups are tags in playbook.yml
.PHONY: install install-dev lint

install: $(ANSIBLE_BIN)
	@$(PLAYBOOK) --tags=shell,ssh,cli,emacs

install-dev: $(ANSIBLE_BIN)
	@$(PLAYBOOK) --tags=dev

# ansible-lint: apt/brew install ansible-lint, or pipx install ansible-lint
lint: $(ANSIBLE_BIN)
	$(ANSIBLE_BIN) playbook.yml --syntax-check
	$(ANSIBLE_LINT)
	$(SHELLCHECK) ../shell/bash/*.bash

/usr/bin/ansible-playbook:
	sudo apt-get update
	sudo apt-get install -y ansible

# Order-only: brew updating itself must not reinstall ansible
/opt/homebrew/bin/ansible-playbook: | /opt/homebrew/bin/brew
	/opt/homebrew/bin/brew install ansible

# Stop if the download fails instead of running an empty script
/opt/homebrew/bin/brew:
	script="$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" && /bin/bash -c "$$script"

