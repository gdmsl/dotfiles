# Deploy commands
# Usage: make <target> <config> [HOST=<ssh host>]
#
#   make deploy shed HOST=192.168.1.50
#
# <config> is the NixOS config to use. HOST is the machine it goes to: an IP, a
# hostname or an alias from ~/.ssh/config. It defaults to the config's name.

# The nixosConfigurations in flake.nix.
CONFIGS := yara nomad shed
CONFIG := $(filter $(CONFIGS),$(MAKECMDGOALS))

# Not ?=, which would pick up a HOST variable exported by the shell.
HOST = $(CONFIG)

require-config = $(if $(filter 1,$(words $(CONFIG))),,$(error Name one config: $(CONFIGS)))

# deploy-rs rolls back unless it can reconnect over SSH within this many seconds.
# Its default of 30 is short for an activation that restarts sshd and tailscaled.
CONFIRM ?= 300

.PHONY: help build deploy ssh $(CONFIGS)

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-10s\033[0m %s\n", $$1, $$2}'

build: ## Build a config here, without deploying (make build shed)
	$(require-config)nix build --no-link --print-out-paths .#nixosConfigurations.$(CONFIG).config.system.build.toplevel

# --skip-checks: deploy-rs otherwise runs `nix flake check`, which builds every host.
deploy: ## Deploy a config over SSH (make deploy shed HOST=192.168.1.50)
	$(require-config)nix run .#deploy-rs -- .#$(CONFIG) --skip-checks --confirm-timeout $(CONFIRM) --hostname $(HOST)

ssh: ## SSH into a machine (make ssh shed, or make ssh HOST=192.168.1.50)
	$(if $(HOST),,$(error Name a config or set HOST))ssh gdmsl@$(HOST)

# Lets the config name follow the target without make trying to build it.
$(CONFIGS):
	@:
