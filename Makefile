MAIN         := a_maze_ing.py
APP_FILES    := $(MAIN) ops.py
CONFIG       ?= config.txt
PACKAGE      := mazegen

PY           := python3
VENV         := .venv
PYTHON       := $(VENV)/bin/python
PIP          := $(PYTHON) -m pip --disable-pip-version-check
DEV_TOOLS    := flake8 mypy build
TOOLS_STAMP  := $(VENV)/.dev-tools-installed

TEST_DIR     ?= /tmp/a-maze-ing-package-test
TEST_PY      := $(TEST_DIR)/venv/bin/python

LINT_EXCLUDE := $(VENV),build,dist,*.egg-info
MYPY_FLAGS   := --warn-return-any --warn-unused-ignores \
                --ignore-missing-imports --disallow-untyped-defs \
                --check-untyped-defs

BOLD  := \033[1m
GREEN := \033[32m
CYAN  := \033[36m
RESET := \033[0m

.DEFAULT_GOAL := help

##@ Help

help: ## Show this list of commands
	@printf "\n$(BOLD)A-Maze-ing$(RESET)  usage: make $(CYAN)<target>$(RESET)\n"
	@awk 'BEGIN {FS = ":.*## "} \
		/^##@/ { printf "\n$(BOLD)%s$(RESET)\n", substr($$0, 5) } \
		/^[a-zA-Z_-]+:.*## / { printf "  $(CYAN)%-15s$(RESET) %s\n", $$1, $$2 }' \
		$(MAKEFILE_LIST)
	@printf "\n  Options: CONFIG=<file>  (default: $(CONFIG))\n\n"

##@ Setup

$(PYTHON):
	@$(PY) -c 'import sys; sys.exit(sys.version_info < (3, 10))' || \
		{ printf "Python 3.10 or newer is required.\n"; exit 1; }
	@$(PY) -m venv $(VENV)
	@printf "$(GREEN)Virtual environment created in $(VENV)/$(RESET)\n"

venv: $(PYTHON) ## Create the virtual environment only

install: venv ## Create .venv and install flake8, mypy and build
	@$(PIP) --version >/dev/null 2>&1 || { \
		printf "pip in $(VENV) is broken, recreating $(VENV)\n"; \
		rm -rf $(VENV) && $(PY) -m venv $(VENV); }
	@$(PIP) install --quiet $(DEV_TOOLS)
	@touch $(TOOLS_STAMP)
	@printf "$(GREEN)Installed in $(VENV): $(DEV_TOOLS)$(RESET)\n"
	@printf "Next: make run   or   make package\n"

$(TOOLS_STAMP):
	@$(MAKE) --no-print-directory install

##@ Run

run: venv ## Run the maze generator (CONFIG=config.txt)
	@$(PYTHON) $(MAIN) $(CONFIG)

debug: venv ## Run it under pdb, Python's debugger
	@$(PYTHON) -m pdb $(MAIN) $(CONFIG)

##@ Code quality

lint: $(TOOLS_STAMP) ## flake8 + mypy with the subject's flags
	$(VENV)/bin/flake8 . --extend-exclude '$(LINT_EXCLUDE)'
	$(VENV)/bin/mypy . $(MYPY_FLAGS)

lint-strict: $(TOOLS_STAMP) ## flake8 + mypy --strict
	$(VENV)/bin/flake8 . --extend-exclude '$(LINT_EXCLUDE)'
	$(VENV)/bin/mypy . --strict

##@ Packaging

package: $(TOOLS_STAMP) ## 1. Rebuild mazegen-*.whl and mazegen-*.tar.gz
	@rm -f $(PACKAGE)-*.whl $(PACKAGE)-*.tar.gz
	@$(PYTHON) -m build --quiet --outdir .
	@rm -rf build *.egg-info
	@printf "$(GREEN)Package rebuilt:$(RESET)\n"
	@ls -l $(PACKAGE)-*.whl $(PACKAGE)-*.tar.gz

package-check: ## 2. Install it in a separate venv and test it
	@ls $(PACKAGE)-*.whl >/dev/null 2>&1 || \
		{ printf "No $(PACKAGE)-*.whl found, run: make package\n"; exit 1; }
	@rm -rf $(TEST_DIR)
	@mkdir -p $(TEST_DIR)
	@$(PY) -m venv $(TEST_DIR)/venv
	@$(TEST_PY) -m pip install --quiet --disable-pip-version-check \
		$(PACKAGE)-*.whl
	@cp $(APP_FILES) $(CONFIG) $(TEST_DIR)/
	@printf "Separate venv and program copy in $(TEST_DIR)\n"
	@cd $(TEST_DIR) && $(TEST_PY) -c 'import sys, mazegen; \
		print("mazegen imported from", mazegen.__file__); \
		sys.exit("site-packages" not in mazegen.__file__)' || \
		{ printf "That is not the installed package.\n"; exit 1; }
	@cd $(TEST_DIR) && printf '4\n' | \
		$(TEST_PY) $(MAIN) $(notdir $(CONFIG)) >/dev/null
	@printf "$(GREEN)$(MAIN) works with the installed package.$(RESET)\n"

package-run: ## 3. Use the program with the installed package
	@test -x $(TEST_PY) || $(MAKE) --no-print-directory package-check
	@cd $(TEST_DIR) && $(TEST_PY) $(MAIN) $(notdir $(CONFIG))

package-test: ## Steps 1, 2 and 3 in one go (the evaluation flow)
	@$(MAKE) --no-print-directory package
	@$(MAKE) --no-print-directory package-check
	@$(MAKE) --no-print-directory package-run

package-clean: ## Delete the package test folder
	@rm -rf $(TEST_DIR)
	@printf "$(GREEN)Removed $(TEST_DIR)$(RESET)\n"

##@ Cleanup

clean: ## Remove caches and build leftovers
	@find . \( -path ./$(VENV) -o -path ./.git \) \
		-prune -o -type d -name __pycache__ -exec rm -rf {} +
	@find . \( -path ./$(VENV) -o -path ./.git \) \
		-prune -o -type f -name '*.py[co]' -exec rm -f {} +
	@rm -rf .mypy_cache build dist *.egg-info
	@printf "$(GREEN)Caches removed.$(RESET)\n"

fclean: clean package-clean ## clean + delete .venv and the test folder
	@rm -rf $(VENV)
	@printf "$(GREEN)Virtual environment removed.$(RESET)\n"

re: fclean install ## Rebuild the environment from scratch

.PHONY: help venv install run debug lint lint-strict package package-check \
        package-run package-test package-clean clean fclean re