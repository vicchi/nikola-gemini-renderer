"""
Installable wrapper around the render_gemini Nikola plugin

Nikola has no entry-point discovery, so a site adds RENDER_GEMINI_PLUGIN_DIR to EXTRA_PLUGINS_DIRS if not
installing from the plugin index.
"""

from __future__ import annotations

from pathlib import Path

RENDER_GEMINI_PLUGIN_DIR = Path(__file__).parent

__all__ = ['RENDER_GEMINI_PLUGIN_DIR']
