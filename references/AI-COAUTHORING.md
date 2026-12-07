# AI co-authoring (SKILL.md §8.4)

Detail for [SKILL.md](../SKILL.md) §8.4. Load this when deciding whether a commit needs a `Co-authored-by:` trailer for an AI assistant.

When an AI assistant materially shapes a commit, attribute via `Co-authored-by:` so credit and traceability survive in `git log` and `git shortlog`. This is increasingly common practice as agentic tools take a larger share of authorship.

**When to add the trailer**:

| Scenario | `Co-authored-by:`? |
|---|:--:|
| AI wrote ≥30% of the diff (substantial code generation, not just suggestions) | ✅ |
| AI proposed the architecture / approach that shaped the commit | ✅ |
| AI authored the commit message itself, with you accepting most of it | ✅ |
| AI auto-completed individual lines (Copilot inline suggestions) without architectural input | ❌ |
| AI explained an API or pointed at docs but you wrote the code | ❌ |
| AI ran a refactor command (e.g., rename) — purely mechanical | ❌ |

**Common identities** (use whichever your tool documents — the email is canonical for GitHub coauthor rendering):

```
Co-authored-by: Claude <noreply@anthropic.com>
Co-authored-by: GitHub Copilot <copilot@github.com>
Co-authored-by: Cursor <noreply@cursor.com>
Co-authored-by: Gemini Code Assist <noreply@google.com>
```

**Multiple AI tools or pair-with-AI**: list all coauthors, one per line:

```
Co-authored-by: Alex Kim <alex@example.com>
Co-authored-by: Claude <noreply@anthropic.com>
```

**Why this matters for AI agents reading history**: the `Co-authored-by:` trailer is one of the strongest signals for an AI agent rebuilding context after `/clear` to know that *another agent* shaped a commit. It informs review weight, debugging hypotheses ("hallucination might be the bug source"), and credit attribution. Skipping the trailer when AI authored substantial work is misleading to the next AI reader as much as to humans.

> **Org policy**: some companies require explicit AI attribution for compliance / IP review; some require it stay out of public history for IP-cleanroom reasons. Check your company policy and bake it into the project dialect.
