# principled-git-commit

> Git commit message skill for Claude Code and other agents that read SKILL.md: Conventional Commits defaults that give way to the repo's own convention, plus the calls models often get wrong (amend after a failed hook, revert format, squash-merge titles, breaking default changes), a commit-msg linter that skips merge / revert / fixup messages, and a per-project dialect file.

[![Made with](https://img.shields.io/badge/Made%20with-Claude%20Skills-blueviolet)](https://docs.claude.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## What it adds

A model already writes a passable `feat(api): add ...` line. This skill is for the parts it tends to get wrong:

- **The repo's convention comes first.** Before drafting, the agent reads the dialect file, any commitlint config and the recent `git log`, and copies the format, scope words and language it finds there. The Conventional Commits defaults apply only where the repo has none.
- **Judgment calls.** A failed pre-commit hook means no commit was made, so `--amend` would rewrite the previous commit. A pushed commit is reverted, not amended, and the revert keeps git's own `Revert "..."` message plus a reason. A changed default that callers inherit is a breaking change. Under GitHub's default squash settings, the PR title becomes the commit summary and the commit list becomes the body.
- **AI attribution.** The agent never adds or strips `Co-authored-by:` on its own.
- **A secrets check** on staged file names before committing.
- **A linter** (`scripts/validate-commit-msg.sh`) for format, length, case, mood, `##` headers and pasted secret values. It skips the messages git writes itself, as commitlint does, so it works as a team commit-msg hook.
- **A project dialect** (`docs/references/COMMIT.md`) for proper nouns, scope catalog, custom trailers and workflow hooks, scaffolded from the repo's history.

## Install

```bash
npx skills add rhino-ty/principled-git-commit -g   # all projects (~/.claude/skills)
npx skills add rhino-ty/principled-git-commit      # this project only (.claude/skills)
```

Or as a Claude Code plugin, from the [rhino-ty/skills](https://github.com/rhino-ty/skills) marketplace:

```
/plugin marketplace add rhino-ty/skills
/plugin install principled-git-commit@rhino-ty
```

It triggers on commit work: writing or reviewing a message, splitting a commit, `git commit`, amend / revert / fixup, commit linting, and the Korean, Japanese and Chinese words for commit.

Where the files land:

| Install | Skill folder |
|---|---|
| `npx skills add ... -g` | `~/.claude/skills/principled-git-commit/` |
| `npx skills add ...` (project) | `<project>/.claude/skills/principled-git-commit/` |
| Claude Code plugin | `~/.claude/plugins/cache/rhino-ty/principled-git-commit/<version>/` (changes on every update, so do not hard-code it) |

## Lint commit messages as a team

Copy the linter into the repository, so the hook works on every clone whether or not the skill is installed:

```bash
mkdir -p .githooks
cp <skill folder>/scripts/validate-commit-msg.sh .githooks/commit-msg
chmod +x .githooks/commit-msg
git config core.hooksPath .githooks     # each teammate runs this once
git add .githooks/commit-msg
```

Errors (exit 1) block the commit; warnings print and let it through. Merge commits, `Revert "..."`, `Reapply "..."`, `fixup!` / `squash!` / `amend!` and bare version messages (`1.2.3`) are skipped. A local hook can be bypassed with `--no-verify`, so add a CI check if the rule must hold, with the same rule engine as the hook (SKILL.md §4.4: commitlint in a Node repo, this script elsewhere).

Use it only in a repo that writes Conventional Commits. A repo with another house style should not lint with this script.

## Generate a project dialect

From the project root:

```bash
bash <skill folder>/scripts/scaffold-dialect.sh
```

It asks five questions (project name, proper nouns, whether to analyse `git log`, workflow, trailers) and writes `docs/references/COMMIT.md`. An agent's shell has no TTY, so pipe the answers in order; see the script header. Edit the result, then commit it. The skill loads `SKILL.md` and the project's dialect file at trigger time.

## Language

`SKILL.md` is English. `lang/ko/README.md` is a Korean reading aid for the principles; the agent always loads the English `SKILL.md`. Commit messages follow the repo's language (English where the repo has no history). See [`lang/README.md`](lang/README.md).

## Layout

```
principled-git-commit/
├── SKILL.md                      # The rules the agent loads
├── lang/ko/README.md             # Korean reading aid for the principles
├── templates/
│   └── DIALECT.template.md       # Project dialect skeleton (rendered by scaffold-dialect.sh)
├── scripts/
│   ├── validate-commit-msg.sh    # Message linter, also a commit-msg hook
│   ├── scaffold-dialect.sh       # Dialect generator
│   └── analyze-history.sh        # git log → scope catalog
├── references/
│   ├── REFERENCES.md             # Sources
│   └── DIALECT-GUIDE.md          # Dialect scaffolding, org-level dialects, verification
└── examples/
    └── good-commits.md           # Annotated example commits
```

## Sources

- [Conventional Commits 1.0.0](https://www.conventionalcommits.org/)
- [commitlint config-conventional](https://github.com/conventional-changelog/commitlint/tree/master/%40commitlint/config-conventional) (100-char header, lowercase subject, type list) and its default ignore list for git-generated messages
- Tim Pope, ["A Note About Git Commit Messages"](https://tbaggery.com/2008/04/19/a-note-about-git-commit-messages.html), and Chris Beams, ["How to Write a Git Commit Message"](https://cbea.ms/git-commit/)
- git documentation for `git revert`, `git interpret-trailers` (git 2.2+, `--parse` since 2.15) and hooks
- `github/awesome-copilot` git-commit skill (workflow steps, starting secrets list)

Full list in [`references/REFERENCES.md`](references/REFERENCES.md). Changes in [`CHANGELOG.md`](CHANGELOG.md).
