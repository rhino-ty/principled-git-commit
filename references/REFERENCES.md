# Sources

## Primary specifications and docs

- **[Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/)**: `type(scope): summary` format, `!` and `BREAKING CHANGE:` notation, type vocabulary. Its FAQ also covers reverting: the spec does not define a revert type, so follow the repo's convention.
- **[`git interpret-trailers`](https://git-scm.com/docs/git-interpret-trailers)**: trailer block format (`Token: value`). The command exists since git 2.2.0 and `--parse` since 2.15; any `Token:` line in the trailer block is read as a trailer.
- **[`git revert`](https://git-scm.com/docs/git-revert)**: documents the generated `Revert "<subject>"` message and recommends explaining why the revert is needed. The skill's SKILL.md §7 builds on this.
- **[`git shortlog`](https://git-scm.com/docs/git-shortlog)**: `--group=trailer:<key>` (git 2.29+) counts trailer values such as `Co-authored-by`.
- **[Linux kernel: submitting patches](https://docs.kernel.org/process/submitting-patches.html)**: imperative mood, `Fixes:` with at least the first 12 characters of the SHA-1.

## Commit-message writing

- **Tim Pope, [A Note About Git Commit Messages](https://tbaggery.com/2008/04/19/a-note-about-git-commit-messages.html)** (2008): summary/body separation, imperative mood, 72-column wrapping.
- **Chris Beams, [How to Write a Git Commit Message](https://cbea.ms/git-commit/)**: popularised the "If applied, this commit will..." test for imperative mood.
- **Karma, [Git Commit Msg](http://karma-runner.github.io/0.10/dev/git-commit-msg.html)**: an early ancestor of Conventional Commits.

## Tooling the defaults are checked against

- **[commitlint `config-conventional`](https://github.com/conventional-changelog/commitlint/tree/master/%40commitlint/config-conventional)**: `header-max-length` 100 and `subject-case` (no sentence, start, pascal, or upper case) match the skill's header length and lowercase-subject rules.
- **[commitlint `is-ignored` defaults](https://github.com/conventional-changelog/commitlint/blob/master/%40commitlint/is-ignored/src/defaults.ts)**: commitlint skips `Merge ...`, `Revert "..."`, `fixup!`, `squash!`, and `amend!` messages by default, which is why the skill leaves git-generated subjects alone.

## Derived patterns

- **[`github/awesome-copilot` git-commit skill](https://skills.sh/github/awesome-copilot/git-commit)**: the workflow-step structure (analyze diff, stage, message) and the idea of a "never commit secrets" blocklist. The blocklist in SKILL.md §4.3 is broader than the original.
