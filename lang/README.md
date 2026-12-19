# Language notes

The agent always loads the English [`SKILL.md`](../SKILL.md). Files under `lang/` are reading aids for people and are not loaded as skills.

- `ko/README.md`: a Korean summary of what the skill does, the five principles and the Korean-repo cases

Earlier versions shipped `lang/ko/SKILL.md` and a recipe to swap it over the installed `SKILL.md`. The Korean file covered only the principles, so a swapped install lost the format, revert, amend and trailer rules. The swap was removed in 0.2.0.

Commit messages follow the repo's language (SKILL.md §1.4). English is the default only for a repo with no history or a dialect that says so.
