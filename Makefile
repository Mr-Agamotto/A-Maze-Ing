CONFIG = config.txt
VENV   = .venv
PYTHON = $(VENV)/bin/python
PIP    = $(PYTHON) -m pip --disable-pip-version-check

help:
	@echo "make install      create .venv and install flake8, mypy and build"
	@echo "make venv         only create .venv"
	@echo "make run          run the program (make run CONFIG=other.txt)"
	@echo "make debug        run the program with pdb"
	@echo "make lint         flake8 + mypy with the subject's flags"
	@echo "make lint-strict  flake8 + mypy --strict"
	@echo "make clean        remove caches and build files"
	@echo "make fclean       clean + remove .venv"
	@echo "make re           fclean + install"

$(PYTHON):
	python3 -m venv $(VENV)

venv: $(PYTHON)

install: venv
	@$(PIP) --version > /dev/null 2>&1 || \
		{ echo "pip is broken, recreating $(VENV)"; \
		rm -rf $(VENV) && python3 -m venv $(VENV); }
	$(PIP) install --quiet flake8 mypy build

run:
	$(PYTHON) a_maze_ing.py $(CONFIG)

debug: venv
	$(PYTHON) -m pdb a_maze_ing.py $(CONFIG)

lint:
	flake8 . --extend-exclude $(VENV),build,dist
	mypy . --warn-return-any --warn-unused-ignores --ignore-missing-imports \
		--disallow-untyped-defs --check-untyped-defs

lint-strict:
	flake8 . --extend-exclude $(VENV),build,dist
	mypy . --strict

clean:
	find . -path ./$(VENV) -prune -o -name __pycache__ -type d -exec rm -rf {} +
	find . -path ./$(VENV) -prune -o -name '*.py[co]' -type f -exec rm -f {} +
	find . -path ./$(VENV) -prune -o -name '*.egg-info' -type d -exec rm -rf {} +
	rm -rf .mypy_cache .pytest_cache build dist

fclean: clean
	rm -rf $(VENV)

re: fclean install

.PHONY: help venv install run debug lint lint-strict clean fclean re



