from __future__ import annotations

import configparser
from importlib.metadata import requires, version

from nikola_gemini_renderer import RENDER_GEMINI_PLUGIN_DIR


def test_versions_match() -> None:
    """
    The versions in render_gemini.plugin and pyproject.toml must be in sync
    """

    plugin = configparser.ConfigParser()
    _ = plugin.read(RENDER_GEMINI_PLUGIN_DIR / 'render_gemini.plugin', encoding='utf-8')

    assert plugin['Documentation']['Version'] == version('nikola-gemini-renderer')


def test_requirements_match() -> None:
    """
    The Plugin Index's requirements.txt must list the same dependencies as pyproject.toml
    """

    lines = (RENDER_GEMINI_PLUGIN_DIR / 'requirements.txt').read_text(encoding='utf-8').splitlines()

    assert sorted(lines) == sorted(requires('nikola-gemini-renderer') or [])
