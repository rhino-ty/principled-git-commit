# Project dialect guide (SKILL.md §13.3, §13.5, §13.6)

Detail for [SKILL.md](../SKILL.md) §13 Project Dialect. Load this when scaffolding a dialect, layering org-level dialects, or auditing whether a dialect is enforced. §13.1, §13.2 and §13.4 stay in SKILL.md because they apply on every commit.

### 13.3 Generating a dialect

Run the script from this skill's folder while the shell is in the project root:

```bash
bash <skill-folder>/scripts/scaffold-dialect.sh
# <skill-folder> = the folder this skill was loaded from, e.g.
#   ~/.claude/skills/principled-git-commit   (global install, -g)
#   .claude/skills/principled-git-commit     (project install)
```

It asks five questions: project name, domain proper nouns (comma-separated), whether to run `analyze-history.sh` for the scope catalog (`Y`/`n`), workflow integration (`pdca` / `linear` / `jira` / `none`), and custom trailers (comma-separated). Agent shells have no TTY, so collect the answers from the user first and pipe them, one per line, in that order (prepend `y` if `docs/references/COMMIT.md` already exists and the user agreed to overwrite it):

```bash
printf '%s\n' "Acme" "BoardKit, 친구톡" "Y" "none" "Refs, Closes" \
  | bash <skill-folder>/scripts/scaffold-dialect.sh
```

It writes `docs/references/COMMIT.md` from `templates/DIALECT.template.md`. If stdin runs out early it names the missing answer and leaves the output file untouched.

### 13.5 Org-level dialects (multi-repo organizations)

Companies with N repos that share trailers / scopes / workflow conventions can layer **three** levels instead of two:

```
<skill-folder>/SKILL.md                           ← universal (this skill)
$ORG_HOME/COMMIT.md                               ← org-level dialect (intranet / template repo)
<project>/docs/references/COMMIT.md               ← project-level dialect
```

**How to set up**:

1. Maintain an `acme-eng/commit-dialect` GitHub repo (or similar) with the org-wide `COMMIT.md`.
2. New repos clone that file into `docs/references/COMMIT.md` as a starting template, then add project-specific extensions on top.
3. Org changes (e.g., "we now require `Refs:` for all features") propagate via PRs that copy the updated `COMMIT.md` into each repo.

**What goes in org-level dialect**:

- Common trailers all repos use (e.g., Linear ticket prefix, security-review trailer, AI co-author policy)
- Universal scope catalog (e.g., `apps/`, `packages/`, `infra/` shape if monorepo standard)
- AI attribution policy (when `Co-authored-by:` is required org-wide)
- Squash-merge policy if uniformly adopted

**What stays project-level**:

- Domain proper nouns specific to this product
- Scope catalog from this repo's actual `git log`
- Project-specific examples and anti-patterns

**Override rules**: project-level beats org-level beats universal. Each layer adds, never silently removes — if a project disables an org rule, it documents the disable explicitly in §5 Type Usage Policy or the relevant section.

### 13.6 Verifying dialect enforcement

Even with the structure in §13.1 (whitelist + inverse rule paired), the rules only matter if (a) commits actually follow them and (b) the LLM doesn't silently drift between sessions. Three-layer verification:

1. **Static check — does the dialect have the inverse rule at all?**
   ```bash
   # From repo root. Exits 0 if pattern found.
   grep -Ei "(default.*english|english.*default|whitelist.*only|inverse rule)" docs/references/COMMIT.md
   ```
   Missing → add the §1 / §1.1 split per `templates/DIALECT.template.md`.

2. **Runtime check — recent commits for drift symptoms.**
   ```bash
   # Show last 30 commit subjects; flag rows with non-ASCII (likely native-language drift).
   git log --format='%h %s' -30 | LC_ALL=C grep -P '[^\x00-\x7f]' || echo "(all ASCII — no drift)"
   ```
   Hits are not all violations (whitelisted proper nouns are fine) — review each to confirm it's `친구톡`-style and not `책임 분리`-style prose. Patterns recurring without whitelist hits indicate drift.

3. **Hook layer (project-local, optional)** — a `.claude/hooks/` UserPromptSubmit hook that injects a reminder when "commit"-class keywords appear in user prompts. Reminder-only (`exit 0`), no blocking. Pairs the SKILL invocation requirement with the dialect language rule so the LLM cannot bypass either by reading recent `git log` alone. See `references/` for an example template.

The static check belongs in CI when team size > 1; the runtime check is a periodic audit (monthly or per release); the hook is per-developer.
