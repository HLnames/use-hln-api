"""Hermes plugin wrapper for the use-hln-api skill.

Skill-only plugin: registers every skills/<name>/SKILL.md bundled in this
repo. Makes no network calls, runs no commands, and registers no tools or hooks.
The skill is loaded as `use-hln-api:use-hln-api` via skill_view().
"""

from pathlib import Path


def register(ctx):
    skills_dir = Path(__file__).parent / "skills"
    if not skills_dir.is_dir():
        return
    for child in sorted(skills_dir.iterdir()):
        skill_md = child / "SKILL.md"
        if child.is_dir() and skill_md.is_file():
            ctx.register_skill(child.name, skill_md)
