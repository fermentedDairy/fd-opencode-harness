# Install authored agents into an OpenCode installation.
#
# These targets are thin wrappers around ./install-agents.sh, which owns the copy
# logic and knows how to reach ~/.config/opencode/agents. Delegate to the script
# rather than re-implementing copying here (see AGENTS.md).
#
#   make install-all            # install every agent found in agents/
#   make install MODEL=spec-author      # install just one agent
#   make sync-back              # pull installed *.md back into agents/
#
# Override destination with OC_AGENTS_DEST=/path (forwarded to the script).
# Selection of a single agent uses the MODEL variable -- NOT trailing args: GNU
# Make does not pass positional words after a goal as arguments; it would treat
# them as extra goals needing rules and error out. A variable works for any target.

SHELL := /bin/bash
SCRIPT := $(CURDIR)/install-agents.sh

# Normalise MODEL so both "MODEL=spec-author" and "MODEL=spec-author.md" work by
# stripping any trailing .md and adding it back uniformly. Assumes simple names
# like <id>.md (true for this repo's agents/) rather than arbitrary paths.
_MODEL := $(patsubst %.md,%,$(strip $(MODEL)))

.PHONY: help install-all install sync-back
.DEFAULT_GOAL := help

help:
	@echo "Targets:"
	@echo "  install-all          Install all agents from agents/"
	@echo "  install MODEL=<name> Install a single agent, e.g. 'make install MODEL=spec-author'"
	@echo "  sync-back            Pull currently-installed *.md back into agents/"
	@echo ""
	@echo "Override destination with: OC_AGENTS_DEST=/path make <target>"

install-all:
	$(SCRIPT)

install:
ifndef MODEL
	@printf 'ERROR: specify which agent to install, e.g. make install MODEL=spec-author\n' >&2
	@exit 1
endif
	$(SCRIPT) $(_MODEL).md

sync-back:
	$(SCRIPT) --sync-from-oc
