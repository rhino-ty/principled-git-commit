---
name: principled-git-commit
description: >
  Conventional Commits 1.0.0 plus a best-practice workflow for git commit
  messages that serve four readers: `git log` scanners, `git blame` tracers,
  `git bisect` hunters, and AI agents. Five principles (atomic,
  leaves-repo-green, why-over-what, imperative, searchable), a five-step
  workflow (diff inspection, staging, type decision tree, secrets blocklist,
  pre-commit checklist), breaking-change / revert / amend / trailer
  protocols, and a scaffolder for a per-project `COMMIT.md` dialect.
  ALWAYS use when the user writes, reviews, or improves a commit
  message; asks whether to split a commit, which type fits, or whether a
  change is breaking; is about to run `git commit`; mentions stage / amend /
  revert / fixup / cherry-pick while authoring a commit; or wants a COMMIT.md
  dialect scaffolded. Triggers: commit, git commit, commit message,
  conventional commits, breaking change, changelog, 커밋, 커밋 메시지,
  コミット, 提交. Not for branch / merge / rebase mechanics, CI config, or
  non-git VCS. More triggers under "When to use".
license: MIT
metadata:
  author: rhino-ty
  version: "0.1.6"
---

# Commit Conventions

> Universal commit conventions derived from Conventional Commits 1.0.0 + Tim Pope + `awesome-copilot/git-commit` + a 200-commit empirical study. Project-specific dialect (domain proper nouns, custom trailers, workflow integrations like PDCA) lives in the project's `docs/references/COMMIT.md` — see §13 Project Dialect.
>
> **TL;DR**: `type(scope): summary` (≤100 chars, lowercase, imperative) + 1-2 line context + `- ` bullets. No `##` headers. English body by default. Atomic + leaves-repo-green + why-over-what.

---

## When to use

ALWAYS apply this skill when the user:

1. asks to write, generate, or improve a commit message
2. pastes a commit-message draft for review or critique
3. asks "should I split this commit?" / "what type for this change?" / "is this breaking?"
4. is finishing a logical unit of work and about to run `git commit`
5. mentions stage / staging / amend / revert / fixup / cherry-pick in a commit-authoring context
6. asks how to set up PDCA / Linear / Jira-driven auto-commits
7. requests scaffolding a `COMMIT.md` dialect file for a project

Trigger keywords (multi-lingual):

| Lang | Keywords |
|---|---|
| EN | commit, git commit, stage, commit message, breaking change, conventional commits, revert, fixup, amend, cherry-pick, changelog |
| KO | 커밋, 깃 커밋, 스테이지, 커밋 메시지, 커밋 룰, 컨벤셔널 커밋, 리버트, 되돌리기, 어맨드, 커밋 컨벤션, 커밋 메시지 검토 |
| JA | コミット, git コミット, ステージ, コミットメッセージ, ブレーキングチェンジ, リバート, アメンド |
| ZH | 提交, git 提交, 暂存, 提交信息, 提交消息, 重大变更, 回滚, 修订 |
| ES | commit, mensaje de commit, preparar, cambio incompatible, revertir |
| FR | commit, message de commit, indexer, changement incompatible, revert |
| DE | Commit, Commit-Nachricht, Staging, breaking change, revert |
| IT | commit, messaggio di commit, modifica incompatibile, revert |

Do NOT use for: pure code generation unrelated to git, branch / merge / rebase mechanics not about message authoring, CI/CD pipeline configuration, or non-git version-control systems.

Audience: developers writing git commits; use technical terms directly. A Korean prose variant lives at `lang/ko/SKILL.md` for Korean-first readers. The convention itself stays English-default regardless of variant.

---

## 0. Principles

A commit must satisfy four readers — humans **and** AI:

1. **`git log --oneline` scanner** — wants context from a single line (most common reader)
2. **`git blame <file>` tracer** — wants to know "why is this line here?" while debugging
3. **`git bisect` hunter** — wants to isolate the exact commit that broke production
4. **AI agent** — rebuilds context after `/clear`, reviews PRs, generates changelogs, answers natural-language history queries. Depends on `grep` + embedding search + consistent structure. Atomic units, domain keywords, English body, and explicit trailers are decisive.

The five principles below are the minimum that satisfies all four readers simultaneously. Return here when in doubt.

### 0.1 Atomic — one commit, one intent

Bundle exactly one logical change. Never mix "fix + style + docs" in one commit.

→ **Bisect, revert, and cherry-pick all assume atomic units.** Mixed commits also confuse AI summarization — the LLM grabs one intent and hallucinates the rest as a single coherent change.

> Test: "If I had to revert this commit, would I drag along unrelated changes?" If yes, split.

### 0.2 Leaves repo green — every commit builds clean

Each commit, taken on its own, must pass `tsc --noEmit` + `lint` + `build` (or your project's equivalent green-build set). No "WIP, next commit will fix this."

→ **Bisect signal integrity.** A broken-state commit in the middle of history poisons `git bisect` results — the bisect ends up blaming the wrong commit. AI-driven regression analysis suffers the same way.

### 0.3 Why over what — body explains motivation, not changes

The diff already shows **what** changed. The body's job is **why** — the motivation, the trade-off, the alternative you rejected, the constraint that forced this approach.

→ **Answers the 6-month-later blame question directly.** AI can extract intent from the body without re-deriving it from the diff (diff inference is expensive and prone to misinterpretation).

```
❌ Body: "modify foo.ts to add bar method"        (diff already shows this)
✅ Body: "extract bar() out of inline closure —    (the WHY)
        prevents re-allocation on every render
        causing useMemo deps invalidation"
```

### 0.4 Imperative mood — "If applied, this commit will..."

Summary is in imperative mood. Matches git's own internal messages (`Merge`, `Revert`, `Initial commit`).

→ **Consistent verb pattern.** Auto-changelog tooling and AI classification (type inference, change summarization) both depend on stable verb forms.

```
✅ add idempotency-key support to /v1/payments     (If applied, this commit will add ...)
✅ fix double-render in <Modal> on focus return
✅ migrate auth hashing from bcrypt to argon2id
❌ added idempotency-key support                   (past tense)
❌ adding idempotency-key support                  (gerund)
❌ idempotency-key support added                   (passive)
```

### 0.5 Searchable — keyword-rich summary and body

Name domain nouns, function names, file paths, SoT names, and component names explicitly. Vague verbs (`improve`, `update`, `enhance`, `cleanup`) must be paired with a concrete noun.

→ **Targets `git log --grep` and AI embedding search.** Six months later, a query like "where did we add idempotency keys to the payments endpoint?" should hit exactly one commit. Vague keywords cause AI hallucination; concrete keywords get pinpoint accuracy.

```
❌ feat(api): improve checkout
✅ feat(api/payments): add Idempotency-Key header support with 24h replay window

❌ refactor: cleanup auth helpers
✅ refactor(auth): replace bcrypt with argon2id (memory-hard against GPU attackers)
```

Keyword checklist: scope path / function or component name / pattern name / SoT name / domain enum.

---

## 1. Format

```
type(scope): summary

[optional 1-2 line context — why]

- bullet: concept- or file-level change
- bullet: ...

[optional Verification: block]
[optional trailers — Refs / BREAKING CHANGE / project-dialect trailers]
```

### 1.1 Summary line

| Property | Rule | Note |
|---|---|---|
| Length | **≤100 chars recommended** | Strict 50/72 not enforced — clarity beats brevity rule |
| Form | `type(scope): summary` | Scope is optional but almost always specified |
| Subject case | **lowercase** (`feat(...): add ...`) | Proper nouns retain their case |
| Language | **English by default**. Project-specific proper nouns (e.g., Korean product names) keep their original script — see project dialect | |
| Trailing punctuation | none | |
| Mood | imperative — see §0.4 | |

### 1.2 Body

- **`- ` bullets**, not `##` headers (§5).
- Section labels in plain text: `Verification:` / `Server:` / `Plan + Design:` (not `## Verification`).
- `path: change` pattern (`server/src/foo.service.ts: rewrite`).
- Length follows the why, not a target (§4).
- English-default; switch to native language only when nuance is irretrievable in English.

### 1.3 Three commit surfaces (commit / PR title / squash message)

A commit message can be authored at three different surfaces depending on workflow. They all follow the same §0 principles but differ in audience and constraints:

| Surface | Audience | Constraint |
|---|---|---|
| **Individual commit** (`git commit`) | future-you / blame / bisect | Universal §1 format. Atomic. Leaves repo green. |
| **PR title** (squash-merge teams) | reviewer / changelog / `git log` after squash | Same format as an individual commit: under GitHub's default it becomes the squash summary whenever the PR has 2+ commits (a 1-commit PR uses that commit's title). Write it to §1.1 at PR creation, not at merge. |
| **Squash body** (squash-merge teams) | future-you reading squashed `main` history | GitHub's default body is the list of the PR's commit messages, not the PR description. The description becomes the body only when the repo's squash default is "Pull request title and description". Check before deciding which text must satisfy §1.2: `gh api repos/{owner}/{repo} --jq '.squash_merge_commit_title, .squash_merge_commit_message'` (`PR_BODY` = description, `COMMIT_MESSAGES` = commit list; needs write access to the repo). |

**Trunk-based teams** (no long-running branches): only the **individual commit** surface matters. The other two are absent.

**PDCA / Linear / Jira teams** with feature branches that pre-merge or fast-forward: the individual commit surface is canonical; PR title is informational.

> **Practical**: if your team squash-merges, lint the PR title against §1.1 at PR creation (GitHub Action), and lint the PR description against §1.2. CI rejection at PR-creation time costs less than rejection at merge time.

---

## 2. Types

| Type | Purpose | Example |
|---|---|---|
| `feat` | New feature, new endpoint, new domain | `feat(shared): add phone domain` |
| `fix` | Bug fix, regression repair | `fix(auth): clear refresh token cookie on logout` |
| `refactor` | Behavior unchanged, structure changed (extract / rename / SoT migration) | `refactor(routes): extract route definitions into a single registry` |
| `docs` | Documentation only — markdown, code comments, ref docs | `docs(api): document rate-limit headers for /v1/users` |
| `style` | Visual/formatting only — Tailwind class, badge tone, prettier sweep — no logic change | `style(navbar): align logo wordmark with new brand kit` |
| `chore` | Build, tooling, scaffold, dependency bumps | `chore(deps): bump react 18.3.1 → 19.0.0` |
| `test` | Test additions or regression baselines | `test(checkout): add e2e flow for guest user with split payment` |
| `perf` | Performance-only change (measurable benchmark) | `perf(query): cache user permission lookup (300ms p95 → 12ms)` |
| `ci` | CI / GitHub Actions / pipeline config | `ci(release): cache pnpm store across release matrix` |
| `build` | Build system / bundler / compiler config | `build(rollup): output ESM + CJS from a single externals declaration` |
| `revert` | The output of `git revert` — see §10 | |

> Project may not use every type. If `perf`/`ci`/`build` are unused, document the omission in the project dialect.

---

## 3. Scopes

### 3.1 Single scope

```
feat(client): add ...
fix(server): handle ...
docs(refs): add ...
```

### 3.2 Sub-scope — slash-separated

When a domain has internal modules, use `/` to drill down:

```
refactor(packages/ui/Table): split row-renderer out of Table component
refactor(apps/dashboard/billing): extract invoice form into a hook
refactor(server/auth): unify session cookie attribute setters
fix(api/search): handle empty filter array in query builder
```

### 3.3 Multi-scope — comma-separated

When one commit spans multiple domains (≤3 recommended):

```
docs(claude,ui): document RHF / error / sticky bar / 3-zone patterns
docs(claude,refs): document server phone SoT after unification cycle
```

### 3.4 Feature-scope

Long-running features with their own document chain (PDCA-style cycles, multi-week migrations) can use the feature name directly as scope:

```
feat(auth-rewrite-2026-q2): M1 — replace bcrypt with argon2id verifier
feat(acme-pay-launch): wire Stripe Issuing webhook handler
```

The **scope catalog** is project-specific — projects should record their actual high-frequency scopes in the dialect (see §13.1).

### 3.5 Non-Conventional formats are also valid

Conventional Commits is the dominant format in modern web/JS projects but **not the only valid format**. The §0 founding principles (atomic, leaves-repo-green, why-over-what, imperative, searchable) apply equally to projects using:

| Format | Example | Where it's used |
|---|---|---|
| **Kernel-style** (slash subsystem path, no parens) | `mm/oom_kill: avoid OOM-killer for processes with mm == NULL` | Linux kernel, Postgres, OpenBSD |
| **Bracket-prefix** (older React / jQuery) | `[Component] fix focus restoration on dialog close` | older OSS projects, occasionally still seen |
| **Tag-prefix** (Mozilla / Bug-numbered) | `Bug 1234567 - prevent leaked timer in async fetch` | Firefox, Mozilla projects |
| **No-prefix imperative** (Linus's own style) | `Avoid double free in error path` | small projects, hobby repos |
| **Issue-id prefix** | `ABC-1234: implement export endpoint` | Jira-mandated repos |

This skill defaults to Conventional Commits because it's the most common in the surrounding ecosystem (skills.sh users, Claude/Copilot integrations, npm package conventions). But your dialect file (§13) can declare a different format — the principles still apply, only the surface vocabulary changes.

If your project uses non-Conventional format, document it in dialect §1 alongside the regex/grammar your CI enforces. Consumers of `git interpret-trailers` and changelog generators may need wrapper scripts.

---

## 4. Body Length

Length follows what the reader cannot get from the diff. A self-explanatory change (`fix(button): preserve focus ring on disabled state`) needs no body; a focused fix needs a line of why and a few bullets; a multi-module refactor needs more. Do not pad toward a line count. Past about 80 lines the commit almost certainly bundles two intents (§0.1).

---

## 5. Markdown in Body

`git log` displays the body as raw text. GitHub UI renders markdown but raw output is the primary consumer.

| Element | Use | Reason |
|---|:--:|---|
| `- ` bullets | ✅ standard | natural visual grouping in raw |
| `**bold**` | ✅ sparingly | works in both raw and rendered |
| `` `path/foo.ts` `` (backticks) | ✅ liberally | quote file/symbol names |
| `Section:` plain label | ✅ | pairs with indented bullets |
| `## Header` | ❌ avoid | renders as literal `## Foo` in `git log` |
| `### Sub-header` | ❌ | same |
| Long fenced code blocks | ❌ | short snippets only; longer goes in linked file |
| Tables (`|`) | △ occasional | small comparisons only; large tables belong in PR description |

---

## 6. Breaking Changes

API / SoT / response shape / DB column / env var changes that break callers. Use either or both notations.

### 6.1 `!` notation

```
feat(api)!: rename /v1/users to /v1/people
refactor(shared)!: move stripPhone to @namespace/shared/phone (server inline removed)
```

The `!` after type/scope is itself a breaking-change signal. Searchable via `git log --grep='!:'`.

### 6.2 `BREAKING CHANGE:` footer

```
refactor(shared): migrate phone SoT to @namespace/shared/phone

- 24 server inline calls swapped for stripPhone() import
- DTO @Matches replaced with @IsKoreanPhone() decorator

BREAKING CHANGE: server-side direct imports from @/lib/utils/phone
no longer exist — only @namespace/shared/phone exports the helpers.
Update all import paths.
```

### 6.3 When to flag

- ✅ DTO request/response shape change
- ✅ shared workspace export removal/rename
- ✅ DB schema column drop / NOT NULL added
- ✅ env var rename
- ✅ public API URL change
- ❌ internal implementation change (callers unaffected)
- ❌ optional field addition
- ❌ default value addition with backwards compatibility

---

## 7. Commit Workflow

The five-step flow that produces a green-build atomic commit.

### 7.1 Inspect the diff and the house rules first

Stage and type decisions both flow from the diff. Don't guess — read it.

Before drafting, read the repo's own rules: `docs/references/COMMIT.md` (the dialect, §13), a commitlint config (`commitlint.config.*`, `.commitlintrc*`), and `git log -15 --format=%s`. Where the repo's established convention differs from this skill's defaults (format, subject case, language, length), follow the repo. The defaults here are for repos without a convention; one commit in a foreign style splits `git log --grep` results and breaks whatever commit tooling the repo already runs.

| Situation | Command |
|---|---|
| Unstaged changes | `git diff` |
| Already staged | `git diff --staged` |
| Changed-file list | `git status --porcelain` |
| File history | `git log -p <path>` |
| Volume at a glance | `git diff --stat` |

### 7.2 Staging strategy

| Pattern | Command | When |
|---|---|---|
| Explicit path | `git add server/src/foo.ts client/...` | **default** — guarantees atomic |
| Glob | `git add 'server/**/*.spec.ts'` | grouping homogeneous files |
| Interactive hunk | `git add -p` | one file carries two intents — split here |
| Single directory | `git add docs/03-analysis/` | bundled deliverable |

❌ `git add -A` / `git add .` — risks unrelated changes and secrets, violates §0.1.

> Tip: `git add -p` is the standard tool when one file accidentally accumulates two unrelated changes. Stage the hunks for intent A, commit, then stage hunks for intent B and commit again.

### 7.3 Type decision tree

After §7.1 diff inspection:

| Diff pattern | Type |
|---|---|
| New function / component / file with new behavior | `feat` |
| New endpoint / DB column / event / hook | `feat` |
| Same behavior, structure changed (extract / rename / SoT consolidation) | `refactor` |
| Wrong behavior → correct behavior (user-visible regression fix) | `fix` |
| Test files only (`*.spec.*` / `*.test.*` / `tests/`) | `test` |
| `*.md` / `docs/` / code comments only | `docs` |
| Tailwind class / CSS / badge tone (no logic) | `style` |
| `package.json` / lockfile / `tsconfig.json` / scaffold | `chore` |
| `git revert` output | `revert` |
| API request/response shape / SoT export removal/rename | `<type>!` + §6 footer |

When ambiguous, follow the **largest impact** (e.g., `refactor` plus an incidental `fix` is `refactor`).

### 7.4 Secrets blocklist

`.gitignore` is not enough — a freshly-created secret file may slip in. Verify before commit:

| Pattern | Risk |
|---|---|
| `.env` / `.env.local` / `.env.*` | env vars / DB / API keys |
| `credentials*.json` / `service-account*.json` | auth keys |
| `*.pem` / `*.key` / `*.p12` / `*.pfx` | cryptographic keys |
| `id_rsa` / `id_ed25519` (not `.pub`) | SSH private keys |
| `*.dump` / `*.sql.bak` / `db_backup_*` | production data |
| `.npmrc` (with auth token) | registry token |

Project-specific secret files (vendor SDK `.properties`, signing configs) belong in the dialect.

**Verification command** (each hit needs a look before commit; a token-free `.npmrc` is fine):

```bash
git diff --staged --name-only \
  | grep -iE '\.env(\.[^/]*)?$|\.(pem|key|p12|pfx|dump)$|\.sql\.bak$|(^|/)(credentials|service-account)[^/]*\.json$|(^|/)id_(rsa|dsa|ecdsa|ed25519)|(^|/)\.npmrc$|(^|/)db_backup_' \
  | grep -viE '\.env\.(example|sample|template)$|\.pub$'
```

### 7.5 Pre-commit mental checklist

Lint the drafted message with the bundled script first. It checks the mechanical rules (format, subject case and length, past tense, `##` headers, body length, pasted secret values), so the sweep below can focus on judgment. Skip it when the repo's convention is not Conventional Commits.

```bash
bash <this skill's folder>/scripts/validate-commit-msg.sh msg.txt   # or: ... --stdin < msg.txt
# exit 1 = errors to fix; warnings print to stderr but exit 0
```

Then do a final sanity sweep:

```
[ ] Atomic — one commit = one intent (no split required)              §0.1
[ ] Leaves repo green:                                                §0.2
    - tsc --noEmit (or your typechecker)
    - lint (zero errors on changed files)
    - build (when in doubt)
[ ] Why-over-what — body doesn't restate the diff                     §0.3
[ ] Imperative mood — summary in command form                         §0.4
[ ] Searchable — concrete nouns / paths / function names              §0.5
[ ] No secrets (§7.4 grep returns 0)
[ ] No console.log / debugger statements
[ ] Explicit path stage (not `git add -A`)                            §7.2
[ ] BREAKING CHANGE annotated if compatibility broken                 §6
[ ] Hook failure → fix and create NEW commit (do not amend)           §9
```

---

## 8. Trailers (Footers)

Last block of the body, separated by one blank line. Format `Token: value`. Parseable via `git interpret-trailers --parse`.

### 8.1 Standard trailers

| Token | Use | Example |
|---|---|---|
| `Co-authored-by:` | Pair / AI co-authoring (§8.4) | `Co-authored-by: Claude <noreply@anthropic.com>` |
| `Refs:` | Issue reference (no auto-close) | `Refs: #42` |
| `Closes:` / `Fixes:` | GitHub auto-close | `Closes: #42` |
| `Reviewed-by:` | Reviewer attribution | `Reviewed-by: Daniel <…>` |
| `Signed-off-by:` | DCO (Developer Certificate of Origin) | `Signed-off-by: Foo Bar <…>` |
| `BREAKING CHANGE:` | §6.2 | |

### 8.2 Project dialect trailers

Projects often define their own trailers — examples seen in real codebases:

- `Flag: billing-invoice-pdf-v2` — LaunchDarkly / GrowthBook feature flag named
- `Storybook: components-button--all-variants` — Storybook story link
- `Rollout: 5% → 50% → 100%` — phased rollout plan
- `Plan SC: ABC-001~004` — PDCA-style success-criteria reference
- `Design Ref: §2.1` — design-document section pointer
- `Match Rate: 98%` — gap-analysis match score
- `Reported-by: <name>` — kernel-style report attribution
- `Fixes: <hash>` — kernel-style fix-of-prior-commit pointer

These are not parsed by stock git tooling but are grep-friendly. Define yours in the project's `docs/references/COMMIT.md` and use them consistently.

### 8.3 Conventions

- One blank line between body and trailer block
- No blank lines inside the trailer block — tokens run consecutively
- `Signed-off-by:` only when the project enforces DCO

### 8.4 AI co-authoring

AI attribution is the user's and the tool's decision, not the message author's. When you are the AI writing the commit, use exactly the attribution your harness or the user configures (Claude Code appends its own trailer per its settings, and a user may turn it off); do not add or strip `Co-authored-by:` on your own. An org policy that requires or forbids AI attribution belongs in the dialect.

---

## 9. Amend / Fixup Rules

`--amend` is dangerous. Stay strict:

| Situation | Allowed? | Alternative |
|---|:--:|---|
| Most recent commit, **before push** | ✅ | typo / forgotten file |
| Most recent commit, **after push** | ❌ | new commit (`fix(scope): ...` or `revert: ...`) |
| Older than HEAD | ❌ | new commit fix-up — never rewrite published history |
| Pre-commit hook failed | ❌ amend | hook failure means the commit didn't form — fix and create a fresh commit |

### 9.1 `fixup!` / `squash!` autosquash flow (optional)

Pre-merge interactive rebase:

```bash
git commit --fixup=<hash>           # message: "fixup! original summary"
git rebase -i --autosquash <base>
```

Use only on **unpublished** commits. Once pushed, treat history as immutable.

---

## 10. Reverts

Use `git revert <hash>` and keep the auto-generated message — but always add the **reason**.

### 10.1 Format

```
revert: feat(api): add idempotency keys to /v1/payments

This reverts commit 8a3b9c2d... .

Reason: idempotency-key TTL of 24h, combined with a Redis cluster
failover at 03:42 UTC, caused all replays in the 5-minute window
after failover to bypass deduplication and produce duplicate charges
(post-mortem #INC-2031). The fix is to persist replay records to
durable storage rather than Redis-only, which requires a schema
migration. Reverting until the durable-storage variant lands.

Refs: 8a3b9c2
Refs: #INC-2031
```

### 10.2 Rules

- Summary: `revert: <original summary>` (type=`revert`)
- First body line: `This reverts commit <full-hash>.`
- Then **mandatory reason** — what failed, why we backed out
- Original hash as `Refs:` trailer for cross-link

---

## 11. Anti-patterns

| Anti-pattern | Why bad | Replacement |
|---|---|---|
| `## ` headers in body | renders raw, 5/200 outlier in study | plain `Section:` label |
| Listing every file in body | noise — `git show --stat` covers it | concept-level grouping |
| 80+ line body for single-module change | reviewer fatigue, scope creep | split |
| `update files` / `wip` / `fix bug` / `improve form` (vague summary) | violates §0.5 — `git log --grep` blind, AI embedding noisy, blame meaningless | scope path + concrete noun + function/component name |
| Mixing concerns (auth fix + style + docs) | violates §0.1, breaks bisect | atomic commits |
| Native-language summary in monolingual prose | grep-unfriendly, AI cross-lingual cost | English + project-defined proper nouns only |
| **Partial native-language drift** — body/summary creeps into native prose beyond the dialect whitelist (e.g., `docs: lifecycle 책임 분리 + adapter parity` where only `친구톡`-style nouns are whitelisted) | LLM reading recent `git log` sees whitelisted native terms → over-generalizes to "native prose is OK" → drift compounds across cycles. Affects any locale where the dialect lists native proper nouns (ko / ja / zh / es / de / pt / ...) | Dialect MUST pair the whitelist with an explicit inverse rule ("default = English; native only for §1 whitelist"). Concrete drift examples per language help (책임 분리 → responsibility separation, 責任分離 → responsibility separation, separación de responsabilidades → responsibility separation). See §13.1 dialect guide + §13.6 verification in `references/DIALECT-GUIDE.md` |
| `--no-verify` / amending published commits | hook bypass / blame breakage | §9 — new commit fix-up |
| `git add -A` blanket staging | risks secrets and unrelated files | explicit path stage |
| Body restates the diff (WHAT only) | violates §0.3 | center the WHY |
| Past or progressive tense (`added`, `adding`) | violates §0.4 | imperative `add` |
| Missing BREAKING CHANGE annotation | callers unaware | §6 `!` or footer |
| WIP / "next commit will fix" | violates §0.2 | green build before commit |

---

## 12. Quick Reference

```
✅ § Principles (4 readers: log-scanner / blame / bisect / AI agent)
   atomic / leaves-repo-green / why-over-what / imperative / searchable

✅ § Format
   type(scope): summary           ← lowercase, ≤100 chars, imperative
   <blank>
   1-2 line context (why)
   <blank>
   - bullet (concept-level)
   - bullet
   <blank>
   Verification: ...              ← optional
   <blank>
   Token: value                   ← trailers (Refs / BREAKING CHANGE / dialect tokens)

✅ § Workflow (5-step)
   1. Inspect diff (git diff / --staged / status --porcelain)
   2. Stage (explicit path / glob / -p hunks / directory)
   3. Decide type (§7.3 tree)
   4. Secrets grep (§7.4)
   5. Pre-commit checklist (tsc + lint + build + console.log + atomic)

✅ § Auto-commit boundary signals (project-defined)
   Project dialect declares phase boundaries (e.g., PDCA Plan/Design/Do/Check/Act).
   Push / force / rebase / branch deletion remain user-triggered.

❌ ## headers / 80+ line single-module / "update"·"wip" / mixed concerns
❌ amending published commits / --no-verify / git add -A
❌ WHAT-only body / past tense summary / missing BREAKING annotation
```

---

## 13. Project Dialect

This skill provides the universal layer. Project-specific extensions live in `<project>/docs/references/COMMIT.md` (the **dialect** file).

### 13.1 What goes in the dialect

- **Domain proper nouns** — terms that should not be translated (product names, native-language identifiers, regulatory references)
- **Custom scope catalog** — actual high-frequency scopes derived from the project's own `git log` (use `scripts/analyze-history.sh`)
- **Custom trailers** — e.g., `Refs:`, `Closes:`, `Flag:`, `Storybook:`, `Rollout:`, `Plan SC:`, `Design Ref:`, `Match Rate:`, kernel-style `Fixes:` / `Reported-by:`. Whatever your team uses consistently.
- **Workflow integrations** — auto-commit boundary signals (PDCA phase completion, Linear ticket close, Jira transition, etc.)
- **Project-specific examples** — annotated commits from this repo's actual log
- **Type usage policy** — if `perf`/`ci`/`build` are unused, document it
- **Default language + explicit inverse rule** — if the dialect whitelists any native-language terms, state the default in the same section: "everything outside §1 is English." Whitelist-alone invites LLM over-generalization (§11 anti-pattern: *partial native-language drift*). Applies symmetrically to Korean / Japanese / Chinese / Spanish / German / Portuguese / any non-English domain vocabulary. The `templates/DIALECT.template.md` from v0.1.5 onward models this pairing as the §1 / §1.1 split — adopt that structure when authoring a new dialect.

### 13.2 What does NOT go in the dialect

- Anything in this skill's §0-§12 — the universal layer is the source of truth
- New principles — if you find a generalizable principle, contribute it back to the skill instead

### 13.3 Generating, layering, and verifying a dialect

Read [`references/DIALECT-GUIDE.md`](references/DIALECT-GUIDE.md) when scaffolding a dialect, layering org-level dialects, or auditing dialect enforcement:

- **§13.3 Generating a dialect**: run `scripts/scaffold-dialect.sh` from this skill's folder; it renders `templates/DIALECT.template.md` into `docs/references/COMMIT.md`
- **§13.5 Org-level dialects**: universal skill → org `COMMIT.md` → project `COMMIT.md`, project beats org beats universal
- **§13.6 Verifying dialect enforcement**: static grep for the inverse rule, non-ASCII subject scan, optional reminder hook

### 13.4 Loading order at runtime

When this skill triggers:

1. Load `SKILL.md` (this file) — universal layer
2. Detect `<project>/docs/references/COMMIT.md` — if present, load and apply on top; without one, the repo's existing style still wins (§7.1)
3. If no dialect exists, do not offer to scaffold one on a routine commit; scaffold when the user asks (§13.3)

---

## 14. Source Attribution

- [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) — type/scope/body format, `!` and `BREAKING CHANGE:` notation
- Tim Pope, ["A Note About Git Commit Messages"](https://tbaggery.com/2008/04/19/a-note-about-git-commit-messages.html) — imperative mood, summary/body structure
- `github/awesome-copilot@git-commit` (29.6K installs) — workflow steps, type detection, secrets blocklist
- The author's 200-commit review of a private codebase (2026-05) — the ≤100-char lowercase summary, bullet bodies without `##` headers, sub-scope (`/`) and multi-scope (`,`) conventions, module-tag pattern in long-running cycles

---

## Version

Release history lives in [`CHANGELOG.md`](CHANGELOG.md).
