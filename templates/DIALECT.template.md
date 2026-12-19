# {{PROJECT_NAME}} — Commit Dialect

> Project-specific extensions to commit conventions. The **universal layer** lives in the installed skill folder: `~/.claude/skills/principled-git-commit/SKILL.md` for a global install (`npx skills add ... -g`), or `<project>/.claude/skills/principled-git-commit/SKILL.md` for a project install. Read that first. Script paths below (`scripts/...`) are relative to that skill folder.
>
> This dialect file extends the universal layer with **project-specific facts only** — domain proper nouns, custom scope catalog, custom trailers, workflow integrations. Precedence: this project dialect beats an org dialect, which beats the universal layer; and the repo's own established convention wins over the skill's defaults.

---

## 1. Language Default & Domain Proper Nouns

**Default language: English** — summary AND body both. The whitelist in §1.1 is the **only** native-language allowed. Anything outside the whitelist must be translated.

This explicit inverse rule blocks the *partial native-language drift* anti-pattern (universal SKILL.md §8): LLMs reading recent `git log` see whitelisted native terms and over-generalize to "native prose is OK", which compounds across commits. Whitelist-alone is not enough — the default must be stated.

Concrete drift examples (replace with patterns relevant to your locale):
- ❌ `책임 분리` (ko) → ✅ `responsibility separation`
- ❌ `責任分離` (ja) → ✅ `responsibility separation`
- ❌ `separación de responsabilidades` (es) → ✅ `responsibility separation`
- ❌ `진행중 발송` (ko) → ✅ `in-progress send`
- ✅ `친구톡 발송`, `LGPD 컴플라이언스` — whitelist hits, keep as-is

File paths / function names / shared symbols stay in code form (English / camelCase / kebab-case) regardless of locale.

### 1.1 Whitelist (proper nouns — keep in original script)

Terms that should NOT be translated. Keep in original script in summary and body.

{{DOMAIN_NOUNS}}

> Example entries (mix-and-match — pick whatever fits your project):
> - **Brand names** — `BoardKit`, `Acme Pay`, `LDAP-Bridge`
> - **Native-language regulatory terms** — `친구톡` (KakaoTalk friend channel), `정통망법` (Korean privacy statute), `LGPD` (Brazilian privacy law)

---

## 2. Scope Catalog (from git log)

Top-frequency scopes from this repo's actual `git log`. Keep this section regenerated periodically via the skill's `scripts/analyze-history.sh` (run from the project root).

{{SCOPE_CATALOG}}

> Example entries (replace with your `git log` analysis output):
> | Scope | Frequency | Description |
> |---|:--:|---|
> | `apps/dashboard` | 24 | Next.js dashboard app |
> | `packages/ui` | 31 | Shared component library |
>
> Run the skill's `scripts/analyze-history.sh 200` from the project root to derive your real catalog.

### 2.1 Sub-scopes in active use

`{{SUB_SCOPES}}`

### 2.2 Multi-scope examples

`{{MULTI_SCOPE_EXAMPLES}}`

### 2.3 Feature-scopes (long-running cycles)

`{{FEATURE_SCOPES}}`

---

## 3. Custom Trailers

Project-specific trailer tokens used in this repo. Git reads any `Token: value` line in the trailer block (`git interpret-trailers --parse`, git 2.15+), so these stay machine-readable as well as grep-friendly.

{{CUSTOM_TRAILERS}}

> Example entries (pick whatever your team uses consistently):
> | Token | Purpose | Example value |
> |---|---|---|
> | `Refs:` | Linear / Jira / GitHub issue reference | `#42` or `ACM-1234` |
> | `Flag:` | Feature-flag involved | `Flag: billing-invoice-pdf-v2` |
> | `Fixes:` | Kernel-style "fix-of-prior-commit" pointer | `Fixes: abc123def456 ("subsystem: refactor X")` |

---

## 4. Workflow Integration

Auto-commit boundaries — phases at which the commit boundary is automatic, not user-triggered. Universal §0.1 (atomic) still governs each commit.

{{WORKFLOW_INTEGRATION}}

> Example A — **PDCA-driven projects** (Plan / Design / Do / Check / Act phases):
>
> | Phase boundary | Auto-commit | Example summary |
> |---|:--:|---|
> | Plan document complete | ✅ | `docs(<feature>): plan v1.0 (N FRs / M decisions)` |
> | Do — each module complete | ✅ | `feat(<feature>): Mn — concrete deliverable` |
>
> Example B — **Squash-merge PR projects**: the squashed message MUST follow universal §1 (see §1.3); CI gates the merge. Commits inside the feature branch are manual WIP.
>
> User-triggered regardless of project style: `git push --force` / branch deletion / interactive rebase / history rewrite.

---

## 5. Type Usage Policy

Universal types used in this project: {{ACTIVE_TYPES}}

Universal types **not used** in this project: {{INACTIVE_TYPES}}

> Document why a type is unused (e.g., "no `perf` because no benchmark suite") so future contributors know.

---

## 6. Project-Specific Examples

Annotated good commits from this repo's history:

{{EXAMPLES}}

> Example:
>
> ```
> feat(packages/ui): add <DataTable> with virtualization (Closes ACM-1234)
>
> Adds a virtualized table component for the dashboard inventory page —
> the existing <Table> rendered all rows synchronously, which OOMed at
> ~10k rows on low-memory devices. Uses TanStack Table v8 +
> react-virtuoso.
>
> - packages/ui/src/DataTable/* (component + types + tests)
> - Storybook: components-ui-data-table--all-variants
> - API mirrors <Table> so call sites swap with one rename
>
> Closes: ACM-1234
> Storybook: components-ui-data-table--all-variants
> ```
>
> Why this works: scope = `packages/<package-name>` (monorepo convention), summary names the concrete component and ticket, body explains the WHY (OOM at 10k rows), trailers cross-link the ticket and the Storybook story.
>
> Replace this section with **2-3 of your own real commits** with annotations explaining what makes them work in your team's context.

---

## 7. Anti-Patterns Specific to This Project

In addition to universal §8 anti-patterns:

{{PROJECT_ANTI_PATTERNS}}

> Example entries — replace with patterns your team has actually had to call out:
> - **Translating brand or regulatory names** (e.g., `BoardKit → "board kit"`) — loses precision and breaks `git log --grep`
> - **PR titles without `type(scope):`** — bot rejects at merge time but wastes a review cycle; title PRs from the start
> - **Squashing without rewriting the PR body** — the auto-generated WIP-commit list is not a commit body (see universal `examples/good-commits.md`, "Squashed PR with thrown-away history")

---

## Version History

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 0.1 | {{DATE}} | Initial dialect scaffolded by `principled-git-commit@{{SKILL_VERSION}}` | scaffold |
