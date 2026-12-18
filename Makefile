# Virtual environment helpers, built on venv.sh. Run `make` to list the targets.
#
# make cannot change the shell you run it from, so `make activate` opens a new
# shell with .venv active, and `make deactivate` (run inside it) closes that
# shell and returns you to the one you started from.
#
# Pick a different interpreter with: make create PYTHON=python3.12

VENV  := .venv
STAMP := $(VENV)/.installed

.DEFAULT_GOAL := help
.PHONY: help create activate deactivate clean

help: ## Show this help
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*## "} {printf "  make %-11s %s\n", $$1, $$2}'

create: $(STAMP) ## Create .venv and install requirements.txt (reinstalls when it changes)

# The stamp is newer than requirements.txt once its packages are installed.
$(STAMP): $(wildcard requirements.txt)
	@bash ./venv.sh create
	@touch $@

activate: $(STAMP) ## Open a new shell with .venv active (creates .venv first if needed)
	@bash ./venv.sh activate

deactivate: ## Leave the shell opened by make activate
	@bash ./venv.sh deactivate

clean: ## Delete .venv (deactivate it first if it is active)
	rm -rf $(VENV)
