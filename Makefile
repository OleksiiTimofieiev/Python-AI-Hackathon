# Virtual environment helpers, built on venv.sh. Run `make` to list the targets.
#
# make runs each recipe in a child shell, so it cannot activate or deactivate
# the virtual environment in *your* shell: those two targets print the command
# to run instead.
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

activate: $(STAMP) ## Show how to activate .venv (creates it first if needed)
	@echo "make cannot change your current shell. Run:"
	@echo "    source venv.sh activate"

deactivate: ## Show how to deactivate .venv
	@echo "make cannot change your current shell. Run:"
	@echo "    source venv.sh deactivate"

clean: ## Delete .venv (deactivate it first if it is active)
	rm -rf $(VENV)
