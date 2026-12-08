# Floydspace Nix Configuration Flake — Makefile
# Usage: make <target>
# The platform is detected automatically: macOS uses nix-darwin, Linux uses NixOS.

SHELL := /usr/bin/env bash

# nh reads the flake and host from NH_DARWIN_FLAKE (macOS) or NH_OS_FLAKE (NixOS),
# both set in the system configuration, e.g. /path/to/.dotfiles#<host>
ifeq ($(shell uname -s),Darwin)
  NH_CMD := darwin
else
  NH_CMD := os
endif

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; { printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2 }'

.PHONY: switch
switch: ## Apply the configuration for this machine
	nh $(NH_CMD) switch

.PHONY: dry
dry: ## Preview what a switch would change
	nh $(NH_CMD) switch --dry

.PHONY: rollback
rollback: ## Switch back to the previous generation
ifeq ($(NH_CMD),darwin)
	sudo darwin-rebuild switch --rollback
else
	nh os rollback
endif

.PHONY: check
check: ## Evaluate all flake outputs without building
	nix flake check --no-build

.PHONY: update
update: ## Update all flake inputs, or one — usage: make update CHANNEL=nixpkgs
	nix flake update $(CHANNEL)

.PHONY: clean
clean: ## Remove old generations, keeping the last 5
	nh clean all --keep 5
