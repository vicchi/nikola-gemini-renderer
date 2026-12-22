# <img valign="middle" src="https://www.vicchi.org/assets/images/avatar.jpeg" height="64" alt="Gary Gale">&nbsp;nikola-gemini-renderer

[![Lint](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/001-lint.yml/badge.svg?branch=master)](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/001-lint.yml?query=branch%3Amaster) [![Build](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/002-build.yml/badge.svg?branch=master)](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/002-build.yml?query=branch%3Amaster) [![Test](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/003-test.yml/badge.svg?branch=master)](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/003-test.yml?query=branch%3Amaster) [![Release](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/010-release.yml/badge.svg?branch=master)](https://github.com/vicchi/nikola-gemini-renderer/actions/workflows/010-release.yml?query=branch%3Amaster) [![PyPI](https://img.shields.io/pypi/v/nikola-gemini-renderer)](https://pypi.org/project/nikola-gemini-renderer/) [![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue)](https://github.com/vicchi/nikola-gemini-renderer/blob/HEAD/LICENSE.txt) ![Test Coverage](https://raw.githubusercontent.com/vicchi/nikola-gemini-renderer/HEAD/test_coverage/badge.svg)

Nikola plugin that renders posts and pages as gemtext for a Gemini capsule. The plugin's own documentation can be read at [`src/nikola_gemini_renderer/README.md`](https://github.com/vicchi/nikola-gemini-renderer/blob/HEAD/src/nikola_gemini_renderer/README.md), and its settings are in [`conf.py.sample`](https://github.com/vicchi/nikola-gemini-renderer/blob/HEAD/src/nikola_gemini_renderer/conf.py.sample).

## Installation

From the Nikola Plugin Index, which copies the plugin into the site's `plugins/` folder and installs `requirements.txt` with pip:

```sh
nikola plugin -i render_gemini
```

Or as a Python package from PyPI. Nikola has no entry-point discovery, so a site adds the package's plugin folder to `EXTRA_PLUGINS_DIRS`:

```sh
uv add nikola-gemini-renderer
```

```python
# conf.py
from nikola_gemini_renderer import RENDER_GEMINI_PLUGIN_DIR

EXTRA_PLUGINS_DIRS = [str(RENDER_GEMINI_PLUGIN_DIR)]
```

## Development

This repo uses and expects [direnv](https://direnv.net/) and [uv](https://docs.astral.sh/uv/) as dependencies for local development.

Without direnv, `make setup` (`uv sync`) creates the same `.venv` and the `make` targets run each tool through `uv run`.

Using `pip` or another Python package manager will probably work but will require changes to the `Makefile` and CI workflow tooling and isn't supported and hasn't been tested. YMMV.

`make` needs a valid `.env` to exist and terminates if it's missing or has no `FORK`. Copy `.env.sample` to `.env` first; its `FORK` is the local clone of your `getnikola/plugins` fork, `../plugins` by default.

| Command | Purpose |
|---|---|
| `make setup` | Install dependencies |
| `make format-check` | ruff format in check mode, as run in the CI workflows |
| `make lint` | ruff format, ruff check, flake8 with the Plugin Index's settings, mypy and basedpyright |
| `make tests` | pytest under coverage |
| `make test-coverage` | Coverage reports and badge in `test_coverage/` |
| `make requirements` | Write `requirements.txt`, which the Plugin Index installs with pip, from `[project].dependencies` in `pyproject.toml`; `build` and `prepare` run it when `pyproject.toml` is newer |
| `make build` | Build the wheel and sdist into an emptied `dist/` |
| `make check-build` | Build, install the wheel in an isolated environment, import the plugin and check its `.plugin`, README, `conf.py.sample` and `requirements.txt` are present |
| `make clean` | Remove `__pycache__`, the mypy, pytest and ruff caches, `dist/` and macOS AppleDouble `._*` and `.DS_Store` files anywhere in the repo, `.git/` included |
| `make bump` | Set `Version` in `render_gemini.plugin` to `version` in `pyproject.toml` |
| `make prepare` | Copy the plugin, its tests and fixtures into the `getnikola/plugins` fork at `FORK` |

## Releases

1. Set `version` in `pyproject.toml` (`uv version --bump <part>`), then run `make bump`; `tests/test_package.py` fails if the two differ.
2. Push to `master`. `010-release.yml` fails if the plugin's `Version` differs and stops if PyPI already has the version. Otherwise it runs the tests, builds, publishes to PyPI, then creates the `vX.Y.Z` tag and a GitHub release with the wheel and sdist.
3. Run `make prepare` and open a pull request against `getnikola/plugins`.
