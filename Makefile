SHELL := /bin/bash
.ONESHELL:
.SHELLFLAGS := -eu -o pipefail -c
.DELETE_ON_ERROR:
MAKEFLAGS += --warn-undefined-variables
MAKEFLAGS += --no-builtin-rules

ifeq ($(wildcard .env),)
$(error Cannot find a .env file; copy .env.sample to .env and customise)
endif
include .env
export $(shell sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p' .env)

ifeq ($(strip $(FORK)),)
$(error .env has no FORK defined; copy .env.sample to .env and customise)
endif

PLUGIN_INFO := src/nikola_gemini_renderer/render_gemini.plugin
REQUIREMENTS := src/nikola_gemini_renderer/requirements.txt

# Imports the installed plugin and checks the files Nikola and the Plugin Index read are in the wheel
define CHECK_WHEEL
import nikola_gemini_renderer.render_gemini
from nikola_gemini_renderer import RENDER_GEMINI_PLUGIN_DIR as plugin_dir
files = ('render_gemini.plugin', 'README.md', 'conf.py.sample', 'requirements.txt')
missing = [name for name in files if not (plugin_dir / name).is_file()]
assert not missing, f'missing from the wheel: {missing}'
print(f'{plugin_dir}: plugin files present')
endef
export CHECK_WHEEL

# Prints [project].dependencies one per line, keeping their version ranges, from the metadata uv run
# installs from pyproject.toml; importlib.metadata runs on Python 3.10, where tomllib doesn't exist
define PRINT_REQUIREMENTS
from importlib.metadata import requires
print(*requires('nikola-gemini-renderer') or [], sep='\n')
endef
export PRINT_REQUIREMENTS

.DEFAULT_GOAL := help
.PHONY: help
help: ## Show this help message
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z0-9_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' Makefile

.PHONY: setup
setup:	## Install dependencies
	uv sync

.PHONY: lint
lint: format check typing	## Run all linters on the code base

.PHONY: format
format:	## Prettify/format the code base
	uv run ruff format src tests

.PHONY: format-check
format-check:	## Check the code base's formatting without changing it
	uv run ruff format --check src tests

.PHONY: check
check:	## Run the linters on the code base
	uv run ruff check src tests
	uv run flake8 src tests

.PHONY: typing
typing:	## Run the type checkers on the code base
	uv run mypy
	uv run basedpyright

.PHONY: tests
tests:	## Run the tests
	uv run coverage run -m pytest

.PHONY: test-coverage
test-coverage: tests	## Run the tests and generate coverage reports and badge
	uv run coverage report > test_coverage/report.txt
	uv run coverage xml -o test_coverage/report.xml
	uv run coverage html -d test_coverage/html
	uv run genbadge coverage -i test_coverage/report.xml -o test_coverage/badge.svg
	cat test_coverage/report.txt

$(REQUIREMENTS): pyproject.toml
	uv run python -I -c "$$PRINT_REQUIREMENTS" > $@

.PHONY: requirements
requirements: $(REQUIREMENTS)	## Write the Plugin Index's requirements.txt from [project].dependencies in pyproject.toml

.PHONY: build
build: $(REQUIREMENTS)	## Build the package
	uv build --clear

.PHONY: check-build
check-build: build	## Build the package and check the wheel installs with the plugin's files
	uv run --isolated --no-project --with dist/*.whl python -I -c "$$CHECK_WHEEL"

.PHONY: bump
bump:	## Set the plugin's Version to the version in pyproject.toml
	version=$$(uv version --short)
	sed -i "s/^Version = .*$$/Version = $$version/" $(PLUGIN_INFO)
	grep -qx "Version = $$version" $(PLUGIN_INFO) || { echo "$(PLUGIN_INFO) has no Version line" >&2; exit 1; }
	echo "$(PLUGIN_INFO): Version = $$version"

.PHONY: clean
clean:	## Clean caches, build artefacts and macOS AppleDouble and .DS_Store files
	find src tests -type d -name __pycache__ -prune -exec rm -rf {} +
	rm -rf .mypy_cache .pytest_cache .ruff_cache dist
	find . -type f \( -name '._*' -o -name .DS_Store \) -print -delete

.PHONY: prepare
prepare: $(REQUIREMENTS)	## Copy the plugin and its tests into a getnikola/plugins fork at FORK
	test -d "$(FORK)/v8" || { echo "FORK is $(FORK); expected a getnikola/plugins clone with a v8 folder" >&2; exit 1; }
	rsync -a --delete --exclude __init__.py --exclude __pycache__ src/nikola_gemini_renderer/ "$(FORK)/v8/render_gemini/"
	rsync -a --delete tests/data/render_gemini/ "$(FORK)/tests/data/render_gemini/"
	sed 's/nikola_gemini_renderer\.render_gemini/v8.render_gemini.render_gemini/' tests/test_plugin.py > "$(FORK)/tests/test_render_gemini.py"
