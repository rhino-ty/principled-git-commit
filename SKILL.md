---
name: principled-git-commit
description: >
  Git commit message skill: write, split and review commits in Conventional
  Commits style while following the repo's own convention first. Covers
  breaking changes, revert, amend after a failed hook, fixup, squash-merge
  titles, trailers and Co-authored-by, a secrets check before staging, a
  commit-msg lint script that skips merge / revert / fixup messages, and a
  per-project COMMIT.md dialect. ALWAYS use when the user writes, reviews or
  improves a commit message; asks whether to split a commit, which type fits,
  or whether a change is breaking; is about to run `git commit`; mentions
  amend / revert / fixup / squash / cherry-pick while committing; wants commit
  linting or a commit-msg hook; or wants a COMMIT.md dialect scaffolded.
  Triggers: commit, git commit, commit message, conventional commits,
  commitlint, breaking change, 커밋, 커밋 메시지, コミット, 提交. Not for
  branch / merge / rebase mechanics, changelog or release-note generation, CI
  config beyond commit linting, or non-git VCS.
license: MIT
metadata:
  author: rhino-ty
  version: "0.2.0"
---

# Commit Conventions

> Defaults for git commit messages in repos that have no convention of their own. Where a repo already has one, the repo wins (§1.4). Project extensions (proper nouns, custom trailers, workflow hooks) live in the project's `docs/references/COMMIT.md` (§9).
>
> **TL;DR**: read the repo's recent log first. Default form `type(scope): summary` (≤100 chars, lowercase, imperative), a short why, optional `- ` bullets, no `##` headers, one intent per commit.

---

## 0. Principles

A commit is read later by four readers: the `git log --oneline` scanner (has one line to go on), the `git blame` tracer (asks "why is this line here?"), the `git bisect` hunter (needs every commit to build), and an AI agent rebuilding context from history (needs the same things as the other three: one intent, concrete names, consistent structure).

### 0.1 Atomic: one commit, one intent

Never mix a fix, a refactor and a docs change in one commit. Bisect, revert and cherry-pick all assume one intent per commit. When one file carries two intents, split it with `git add -p`.

> Test: "If I reverted this commit, would I drag an unrelated change along?" If yes, split.

### 0.2 Leaves the repo green

Each commit on its own passes the repo's checks (typecheck, lint, tests, build). A broken commit in the middle of history makes `git bisect` blame the wrong commit.

### 0.3 Why over what

The diff shows what changed. The body says why: the motivation, the constraint, the alternative you rejected. Do not restate the diff. Do not invent a reason either: if neither the user nor the diff says why, write no reason or ask.

```
❌ Body: "modify foo.ts to add bar method"        (the diff already shows this)
✅ Body: "extract bar() out of the inline closure
        so useMemo deps stop changing on every render"
```

### 0.4 Imperative mood

The summary completes "If applied, this commit will ..." (Chris Beams): `add`, not `added`, `adding` or `adds`.

### 0.5 Searchable

Name the concrete thing: function, component, endpoint, file, domain term. A vague verb (`improve`, `update`, `cleanup`) needs a noun next to it, so a later `git log --grep` finds the commit.

```
❌ feat(api): improve checkout
✅ feat(api/payments): add Idempotency-Key header support with 24h replay window

❌ refactor: cleanup auth helpers
✅ refactor(auth): merge three session-cookie setters into setSessionCookie()
```

---

## 1. Format

```
type(scope): summary

[why, one to three lines]

[- optional bullets: concept-level changes]

[trailers]
```

### 1.1 Summary line

| Property | Default | Note |
|---|---|---|
| Length | ≤100 chars | commitlint config-conventional `header-max-length`. Pope's and Beams' 50 chars is stricter: follow the repo |
| Form | `type(scope): summary` | Scope is optional. Use the scopes the repo already uses (§1.4) |
| Case | lowercase after the colon | commitlint `subject-case`. Proper nouns keep their case |
| Language | the repo's language | English when the repo has no history or its dialect says so (§8) |
| End | no trailing period | |
| Mood | imperative (§0.4) | |

### 1.2 Body

- One blank line after the summary. Git treats the first paragraph as the subject.
- Length follows the why. A self-explanatory change (`fix(button): keep focus ring on disabled state`) needs no body. Do not pad toward a line count. Past about 80 lines the commit almost certainly bundles two intents (§0.1).
- Bullets are optional, for several concept-level changes. Do not list every file (`git show --stat` does that) and do not repeat the summary as a bullet.
- No `##` headers: `git log` prints them as literal `##`. Use plain labels such as `Verification:`. Backticks around names are fine. Keep code snippets short.

### 1.3 Three commit surfaces (commit / PR title / squash message)

| Surface | Audience | Constraint |
|---|---|---|
| **Individual commit** (`git commit`) | future-you / blame / bisect | §1 format. Atomic. Leaves repo green. |
| **PR title** (squash-merge teams) | reviewer / changelog / `git log` after squash | Same format as an individual commit: under GitHub's default it becomes the squash summary whenever the PR has 2+ commits (a 1-commit PR uses that commit's title and body). Write it to §1.1 at PR creation, not at merge. |
| **Squash body** (squash-merge teams) | future-you reading squashed `main` history | GitHub's default body is the list of the PR's commit messages, not the PR description. The description becomes the body only when the repo's squash default is "Pull request title and description". Check before deciding which text must satisfy §1.2: `gh api repos/{owner}/{repo} --jq '.squash_merge_commit_title, .squash_merge_commit_message'` (`PR_BODY` = description, `COMMIT_MESSAGES` = commit list; needs write access to the repo). |

Trunk-based teams (no long-running branches) have only the individual commit surface.

### 1.4 The repo's convention comes first

Before drafting, read the house rules: `docs/references/COMMIT.md` (the dialect, §9), a commitlint config (`commitlint.config.*`, `.commitlintrc*`), and `git log -20 --format=%s`. Copy what the log shows:

- **Format.** Conventional Commits, kernel `mm/oom_kill: avoid ...`, `[Component] fix ...`, Mozilla `Bug 1234567 - ...`, Jira `ABC-1234: ...`, a Korean bracket style such as `[기능] 주문 내역 페이지네이션`, or plain `Avoid double free ...` are all legitimate. The §0 principles apply to every one of them.
- **Scope vocabulary and granularity.** If the log uses `api`, write `api`, not a new `api/client`. If docs commits have no scope, leave it off.
- **Language, case, and whether bodies use bullets.**

The defaults in this file apply only where the repo shows none. One commit in a foreign style splits `git log --grep` results and breaks whatever commit tooling the repo runs.

---

## 2. Types and scopes

Types follow commitlint config-conventional (Conventional Commits itself defines only `feat` and `fix`):

- `feat` new behaviour · `fix` wrong behaviour made right · `refactor` structure changes, behaviour does not · `perf` faster, with the measured numbers in the body
- `docs` documentation only · `test` tests only · `style` formatting that does not change meaning (whitespace, semicolons, a formatter sweep). A visible CSS or class change is `feat` or `fix`, not `style`
- `build` build system or external dependencies · `ci` CI config · `chore` other maintenance · `revert` (§7)

A diff that fits two types is usually two commits (§0.1). If it truly cannot be split, use the type of the user-visible effect: a bug fix that needed a refactor is `fix`. Calling it `refactor` hides the fix from release tooling, which maps `fix` to a patch release.

Scopes, where the repo already uses them: one word (`api`), a sub-scope with `/` (`api/search`), several with `,` (`docs(claude,ui)`, three at most).

---

## 3. Breaking changes

Mark with `!` after type/scope, a `BREAKING CHANGE:` footer, or both (Conventional Commits 1.0.0; `BREAKING-CHANGE:` means the same).

```
refactor(shared)!: move stripPhone to @acme/shared/phone

BREAKING CHANGE: @/lib/utils/phone no longer exports the phone helpers.
Import them from @acme/shared/phone.
```

Flag it when callers must change code, or when behaviour they rely on changes:

- request or response shape, an exported API removed or renamed, a DB column dropped or made NOT NULL, an env var renamed, a public URL moved
- **a changed default that callers inherit** (timeout 30s → 10s, retries on → off), even when an option can restore the old value

Not breaking: an internal change callers cannot observe, a new optional field, a new option whose default keeps the old behaviour.

---

## 4. Workflow

### 4.1 Read the diff, then the house rules

`git status --porcelain`, `git diff`, `git diff --staged`, then §1.4.

### 4.2 Stage by path

`git add <paths>`, or `git add -p` when one file holds two intents. Not `git add -A` or `git add .`: they sweep in unrelated changes and freshly created secret files.

### 4.3 Secrets check

`.gitignore` does not cover a secret file created a minute ago. Before committing:

| Pattern | Risk |
|---|---|
| `.env` / `.env.local` / `.env.*` | env vars / DB / API keys |
| `credentials*.json` / `service-account*.json` | auth keys |
| `*.pem` / `*.key` / `*.p12` / `*.pfx` | cryptographic keys |
| `id_rsa` / `id_ed25519` (not `.pub`) | SSH private keys |
| `*.dump` / `*.sql.bak` / `db_backup_*` | production data |
| `.npmrc` (with auth token) | registry token |

```bash
git diff --staged --name-only \
  | grep -iE '\.env(\.[^/]*)?$|\.(pem|key|p12|pfx|dump)$|\.sql\.bak$|(^|/)(credentials|service-account)[^/]*\.json$|(^|/)id_(rsa|dsa|ecdsa|ed25519)|(^|/)\.npmrc$|(^|/)db_backup_' \
  | grep -viE '\.env\.(example|sample|template)$|\.pub$'
```

Each hit needs a look before committing (a token-free `.npmrc` is fine). Project-specific secret files belong in the dialect.

### 4.4 Lint the message, then check what a script cannot

In a Conventional Commits repo, run the bundled linter on the exact text you will commit, and report only the checks you actually ran on that text:

```bash
bash <this skill's folder>/scripts/validate-commit-msg.sh msg.txt   # or: ... --stdin < msg.txt
# exit 1 = errors to fix; warnings print to stderr and exit 0
```

It checks format, length, case, mood, `##` headers, body length and pasted secret values. It cannot judge the rest, so check by reading: one intent (§0.1), repo checks pass (§0.2), the body says why without restating the diff or inventing a reason (§0.3), breaking changes flagged (§3).

**As a team hook.** Copy the script into the repo so every clone has it, whether or not the skill is installed, and point git at it:

```bash
mkdir -p .githooks
cp <this skill's folder>/scripts/validate-commit-msg.sh .githooks/commit-msg
chmod +x .githooks/commit-msg
git config core.hooksPath .githooks     # each clone runs this once
```

The script skips the messages git and release tools write themselves (`Merge ...`, `Revert "..."`, `Reapply "..."`, `fixup!` / `squash!` / `amend!`, a bare version such as `1.2.3`), as commitlint does by default, so `git pull` merges, autosquash and `npm version` keep working.

A local hook is bypassed by `--no-verify`, so a rule that must hold also runs in CI. Use **one rule engine** for both, or a commit passes locally and fails in CI:

- **Node repo:** commitlint with `@commitlint/config-conventional`, locally (husky or `core.hooksPath`) and in CI (`npx commitlint --from <base> --to HEAD`). It is stricter than this script: an over-100-char header, an unknown type and a capitalised subject are errors there, warnings here.
- **Any other repo:** the copied script, locally and in CI over each new commit:

  ```bash
  for c in $(git rev-list <base>..HEAD); do
    git log -1 --format=%B "$c" | bash .githooks/commit-msg --stdin || exit 1
  done
  ```

---

## 5. Trailers

The last paragraph, after one blank line: `Token: value` lines with no blank lines between them. Git reads any such token, standard or project-defined: `git interpret-trailers --parse` (git 2.15+) and `git log --format='%(trailers)'`.

| Token | Use | Example |
|---|---|---|
| `Co-authored-by:` | pair or AI co-authoring (§5.1) | `Co-authored-by: Name <email>` |
| `Refs:` | reference without closing | `Refs: #42` |
| `Closes:` / `Fixes:` | GitHub closes the issue, but only once the commit reaches the default branch. The colon is optional | `Closes: #42` |
| `Reviewed-by:` | reviewer | `Reviewed-by: Name <email>` |
| `Signed-off-by:` | only where the project requires the DCO | `Signed-off-by: Name <email>` |
| `BREAKING CHANGE:` | §3 | |

In kernel-style repos `Fixes:` names the commit being fixed instead: `Fixes: 54a4f0239f2e ("subject of that commit")`, at least 12 hex characters. The dialect says which meaning a repo uses. Project trailers (`Flag:`, `Rollout:`, `Plan SC:`) are defined in the dialect and used consistently.

### 5.1 AI co-authoring

AI attribution is the user's and the tool's decision, not the message author's. When you are the AI writing the commit, use exactly the attribution your harness or the user configures (Claude Code appends its own trailer per its settings, and a user may turn it off); do not add or strip `Co-authored-by:` on your own. An org policy that requires or forbids AI attribution belongs in the dialect.

---

## 6. Amend and fixup

| Situation | `--amend`? | Instead |
|---|:--:|---|
| Most recent commit, not pushed | ✅ | typo, forgotten file |
| Pushed, or older than HEAD | ❌ | a new commit; never rewrite published history |
| **A hook failed** | ❌ | see below |

**A failed hook means no commit was made.** `git commit --amend` would then rewrite the previous, unrelated commit. Fix the problem, stage again and run a plain `git commit`. Do not reuse `.git/COMMIT_EDITMSG` blindly: after a commit-msg failure it holds the rejected message, but a pre-commit failure happens before git writes the new message, so the file still holds an older one.

### 6.1 `fixup!` / `squash!` before merging (optional)

```bash
git commit --fixup=<hash>           # message: "fixup! <original summary>"
git rebase -i --autosquash <base>
```

Only on commits that are not yet pushed.

---

## 7. Reverts

A pushed commit is undone with `git revert <hash>`, never by rewriting history.

Keep what git writes: the subject `Revert "<original summary>"` and the line `This reverts commit <full hash>.` Linters skip that subject (commitlint by default, and the bundled script), and tools that pair a revert with its original read that line. Then add the reason; the git-revert documentation recommends explaining why.

```
Revert "feat(search): add fuzzy matching to product search"

This reverts commit a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0.

Search p95 rose from 80ms to 900ms after this landed: the fuzzy
matcher scans every product row. Reverting until it uses the index.
```

If the repo's log uses `revert: <original summary>` instead (the Conventional Commits FAQ suggestion), follow the repo and put the reverted hash in a `Refs:` trailer.

---

## 8. Language drift

A repo whose history is in English stays in English. The risk is partial drift: the dialect whitelists a few native-language proper nouns (`친구톡`, `정통망법`), an agent reading recent `git log` sees native script and over-generalises to "native prose is fine", and phrases such as `책임 분리` creep into summaries and bodies, compounding with every cycle. It hits any locale whose dialect lists native terms (ko, ja, zh, es, de, ...).

The fix: whenever a dialect whitelists native terms, state the inverse rule in the same section, "everything outside this list is English", and give one or two concrete drift examples (`책임 분리` → `responsibility separation`). Verification steps are in `references/DIALECT-GUIDE.md` §9.6.

The opposite case is not drift: a repo whose whole history is in Korean (or another language) keeps that language (§1.4).

Also avoid: `--no-verify` to get past a hook, and amending published commits (§6).

---

## 9. Project dialect

This skill is the universal layer. Project extensions live in `<project>/docs/references/COMMIT.md`.

### 9.1 What goes in the dialect

- **Domain proper nouns** that stay untranslated, with the inverse rule (§8)
- **Scope catalog** taken from the project's own `git log` (`scripts/analyze-history.sh`)
- **Custom trailers** and what each means (`Refs:`, `Flag:`, `Rollout:`, kernel `Fixes:` ...)
- **Workflow hooks**: when a commit is due (PDCA phase end, ticket transition, ...)
- **Type policy**: which types the project uses, and why others are unused
- **House format**, if not Conventional Commits, with the grammar its CI enforces

Not in the dialect: anything this file already says. A generally useful new principle belongs back in this skill.

### 9.2 Loading order

1. This file (universal layer)
2. `<project>/docs/references/COMMIT.md` if present, applied on top. Project beats org beats universal. Without one, the repo's existing style still wins (§1.4)
3. Do not offer to scaffold a dialect on a routine commit; scaffold when the user asks

### 9.3 Generating and verifying

Run `scripts/scaffold-dialect.sh` from the project root to render `templates/DIALECT.template.md` into `docs/references/COMMIT.md`. Org-level dialects and enforcement checks: `references/DIALECT-GUIDE.md`.

---

## 10. Sources

- [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/): `type(scope): summary`, `!` and `BREAKING CHANGE:`, the revert FAQ
- [commitlint config-conventional](https://github.com/conventional-changelog/commitlint/tree/master/%40commitlint/config-conventional): the type list, `header-max-length` 100, `subject-case`; [is-ignored defaults](https://github.com/conventional-changelog/commitlint/blob/master/%40commitlint/is-ignored/src/defaults.ts): the git-generated messages the linter skips
- Tim Pope, ["A Note About Git Commit Messages"](https://tbaggery.com/2008/04/19/a-note-about-git-commit-messages.html): summary plus body, imperative
- Chris Beams, ["How to Write a Git Commit Message"](https://cbea.ms/git-commit/): "If applied, this commit will ..."
- git documentation: [git-revert](https://git-scm.com/docs/git-revert), [git-interpret-trailers](https://git-scm.com/docs/git-interpret-trailers), [githooks](https://git-scm.com/docs/githooks)
- GitHub docs: [squash-merge defaults](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/configuring-commit-squashing-for-pull-requests), [closing keywords](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue)
- `github/awesome-copilot` git-commit skill: the workflow steps and the starting secrets list

Release history: [`CHANGELOG.md`](CHANGELOG.md).
