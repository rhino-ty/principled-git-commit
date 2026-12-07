#!/usr/bin/env bash
# scaffold-dialect.sh — generate a project-specific COMMIT.md dialect file
#
# Usage:
#   ./scaffold-dialect.sh [output-path]
#
# Default output: <cwd>/docs/references/COMMIT.md
#
# Interactive prompts collect:
#   - Project name
#   - Domain proper nouns (terms that should NOT be translated in commits)
#   - Whether to run analyze-history.sh and embed results
#   - Workflow integration (PDCA / Linear / Jira / none)
#   - Custom trailers
#
# Non-interactive runs (an agent's shell has no TTY) pipe one answer per line,
# in prompt order. If the output file already exists, put "y" first to
# confirm the overwrite:
#   printf '%s\n' "Acme" "BoardKit, 친구톡" "Y" "none" "Refs, Closes" \
#     | bash <skill-folder>/scripts/scaffold-dialect.sh
#
# The generated file replaces template placeholders ({{PROJECT_NAME}}, etc.)
# with answers and points users back to the universal SKILL.md.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
TEMPLATE="$SKILL_DIR/templates/DIALECT.template.md"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "ERROR: template not found at $TEMPLATE" >&2
  exit 1
fi

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ERROR: not inside a git repository — run from your project root" >&2
  exit 1
fi

# read under `set -e` exits silently at end of input; say which answer is missing.
ask() {  # ask <var> [prompt]
  local answer
  if ! IFS= read -r -p "${2:-}" answer; then
    echo "ERROR: stdin ended before the answer to: ${2:-$1}" >&2
    echo "       Non-interactive runs must pipe every answer; see this script's header." >&2
    exit 1
  fi
  printf -v "$1" '%s' "$answer"
}

OUTPUT_PATH="${1:-docs/references/COMMIT.md}"
OUTPUT_DIR="$(dirname "$OUTPUT_PATH")"

if [[ -f "$OUTPUT_PATH" ]]; then
  echo "WARNING: $OUTPUT_PATH already exists. Overwrite? [y/N]"
  ask confirm "Overwrite? [y/N] "
  [[ "$confirm" != "y" ]] && exit 0
fi

mkdir -p "$OUTPUT_DIR"

# ─── Prompts ──────────────────────────────────────────────────────────

ask PROJECT_NAME "Project name: "
PROJECT_NAME="${PROJECT_NAME:-MyProject}"

echo "Domain proper nouns to keep un-translated (comma-separated, blank for none):"
ask DOMAIN_NOUNS_RAW "Domain proper nouns: "

ask RUN_ANALYZE "Run analyze-history.sh and embed scope catalog? [Y/n]: "
RUN_ANALYZE="${RUN_ANALYZE:-Y}"

ask WORKFLOW "Workflow integration (pdca / linear / jira / none): "
WORKFLOW="${WORKFLOW:-none}"

echo "Custom trailers (comma-separated, e.g., 'Refs,Closes,Flag,Storybook,Plan SC', blank for none):"
ask CUSTOM_TRAILERS_RAW "Custom trailers: "

# ─── Build sections ───────────────────────────────────────────────────

build_domain_nouns() {
  if [[ -z "$DOMAIN_NOUNS_RAW" ]]; then
    echo "_(none — fill in if your project has terms that should not be translated)_"
    return
  fi
  echo "| Term | Why kept |"
  echo "|---|---|"
  IFS=',' read -ra NOUNS <<< "$DOMAIN_NOUNS_RAW"
  for n in "${NOUNS[@]}"; do
    n="$(echo "$n" | xargs)"
    [[ -n "$n" ]] && echo "| \`$n\` | _(describe why this stays un-translated)_ |"
  done
}

build_scope_catalog() {
  if [[ "$RUN_ANALYZE" =~ ^[Yy]$ ]]; then
    echo "Auto-extracted from \`git log\` (last 200 commits) on $(date +%F):"
    echo ""
    echo '```'
    "$SCRIPT_DIR/analyze-history.sh" 200 2>&1 || echo "(analyze-history.sh failed — fill in manually)"
    echo '```'
  else
    echo "_(run \`$SCRIPT_DIR/analyze-history.sh 200\` and paste the output here)_"
  fi
}

build_workflow() {
  case "$WORKFLOW" in
    pdca|PDCA)
      cat <<EOF
This project uses PDCA cycles. Each phase boundary triggers an automatic commit (no user prompt required).

| Phase boundary | Auto-commit | Example summary |
|---|:--:|---|
| Plan document complete | ✅ | \`docs({{feature}}): plan vX.Y (N FRs / M decisions)\` |
| Design document complete | ✅ | \`docs({{feature}}): design Option C — Pragmatic\` |
| Do — each module complete | ✅ | \`feat({{feature}}): Mn — concrete deliverable\` |
| Check (gap analysis) complete | ✅ | \`docs({{feature}}): gap analysis NN%\` |
| iter-N complete | ✅ | \`fix({{feature}}): iter-N — Gap #N close\` |
| Report complete | ✅ | \`docs(pdca): {{feature}} completion report (Match NN%)\` |

User-triggered (still): \`git push\` / force push / branch deletion / interactive rebase.
EOF
      ;;
    linear|Linear)
      cat <<EOF
This project uses Linear. Reference Linear ticket IDs in trailers:

\`\`\`
Refs: ABC-123
Closes: ABC-456
\`\`\`

Auto-commit boundaries: at the close of each Linear status transition (Triage → Backlog → In Progress → In Review → Done).
EOF
      ;;
    jira|Jira)
      cat <<EOF
This project uses Jira. Reference Jira issue keys in summary or trailers:

\`\`\`
feat(API-123): add export endpoint
Refs: API-456
\`\`\`
EOF
      ;;
    *)
      echo "_(no automated workflow — commits are user-triggered as needed)_"
      ;;
  esac
}

build_trailers() {
  if [[ -z "$CUSTOM_TRAILERS_RAW" ]]; then
    echo "_(no project-specific trailers beyond standard \`Refs:\` / \`Closes:\` / \`Co-authored-by:\`)_"
    return
  fi
  echo "| Token | Purpose | Example value |"
  echo "|---|---|---|"
  IFS=',' read -ra TRAILERS <<< "$CUSTOM_TRAILERS_RAW"
  for t in "${TRAILERS[@]}"; do
    t="$(echo "$t" | xargs)"
    [[ -n "$t" ]] && echo "| \`$t:\` | _(describe purpose)_ | _(example)_ |"
  done
}

# ─── Render ────────────────────────────────────────────────────────────

DATE=$(date +%F)
# Stamp the dialect with the installed skill version (SKILL.md frontmatter).
SKILL_VERSION="$(awk -F'"' '/^  version:/ { print $2; exit }' "$SKILL_DIR/SKILL.md")"
SKILL_VERSION="${SKILL_VERSION:-unknown}"

DOMAIN_NOUNS_BLOCK=$(build_domain_nouns)
SCOPE_CATALOG_BLOCK=$(build_scope_catalog)
WORKFLOW_BLOCK=$(build_workflow)
TRAILERS_BLOCK=$(build_trailers)

# Render into a temp file, then move it to the output path. The template is
# read-only input: never edit it in place, or every later run inherits the
# previous run's answers instead of the {{PLACEHOLDERS}}.
#
# Values reach awk through ENVIRON, not `awk -v`: BSD/macOS awk (20200816)
# aborts with "newline in string" on a multi-line -v value, and -v also
# expands backslash escapes. index()/substr() replace tokens literally, so
# `&` or `\` in an answer is copied as typed instead of read as regex syntax.
TMP_OUT="$(mktemp)"
PGC_PROJECT_NAME="$PROJECT_NAME" \
PGC_DATE="$DATE" \
PGC_SKILL_VERSION="$SKILL_VERSION" \
PGC_DOMAIN_NOUNS="$DOMAIN_NOUNS_BLOCK" \
PGC_SCOPE_CATALOG="$SCOPE_CATALOG_BLOCK" \
PGC_WORKFLOW="$WORKFLOW_BLOCK" \
PGC_TRAILERS="$TRAILERS_BLOCK" \
awk '
function replace_all(s, token, value,    out, i) {
  out = ""
  while ((i = index(s, token)) > 0) {
    out = out substr(s, 1, i - 1) value
    s = substr(s, i + length(token))
  }
  return out s
}
{
  line = $0
  line = replace_all(line, "{{PROJECT_NAME}}", ENVIRON["PGC_PROJECT_NAME"])
  line = replace_all(line, "{{DATE}}", ENVIRON["PGC_DATE"])
  line = replace_all(line, "{{SKILL_VERSION}}", ENVIRON["PGC_SKILL_VERSION"])
  if (index(line, "{{DOMAIN_NOUNS}}"))         { print ENVIRON["PGC_DOMAIN_NOUNS"]; next }
  if (index(line, "{{SCOPE_CATALOG}}"))        { print ENVIRON["PGC_SCOPE_CATALOG"]; next }
  if (index(line, "{{WORKFLOW_INTEGRATION}}")) { print ENVIRON["PGC_WORKFLOW"]; next }
  if (index(line, "{{CUSTOM_TRAILERS}}"))      { print ENVIRON["PGC_TRAILERS"]; next }
  if (index(line, "{{SUB_SCOPES}}"))           { print "_(fill from analyze-history.sh sub-scopes section)_"; next }
  if (index(line, "{{MULTI_SCOPE_EXAMPLES}}")) { print "_(fill from analyze-history.sh multi-scopes section)_"; next }
  if (index(line, "{{FEATURE_SCOPES}}"))       { print "_(list long-running feature names if applicable)_"; next }
  if (index(line, "{{ACTIVE_TYPES}}"))         { print "_(list types your project actually uses)_"; next }
  if (index(line, "{{INACTIVE_TYPES}}"))       { print "_(document why each unused type is omitted)_"; next }
  if (index(line, "{{EXAMPLES}}"))             { print "_(paste 2-3 good commits from this repo with annotations explaining why they work)_"; next }
  if (index(line, "{{PROJECT_ANTI_PATTERNS}}")) { print "_(list project-specific patterns you have learned to avoid — e.g. translating proper nouns)_"; next }
  print line
}
' "$TEMPLATE" > "$TMP_OUT"

mv "$TMP_OUT" "$OUTPUT_PATH"

# Show the installed SKILL.md as a project-relative or ~ path, so the pointer
# suggested below works for both project (.claude/skills) and -g installs.
SKILL_MD_HINT="$SKILL_DIR/SKILL.md"
case "$SKILL_MD_HINT" in
  "$PWD"/*)  SKILL_MD_HINT="${SKILL_MD_HINT#"$PWD"/}" ;;
  "$HOME"/*) SKILL_MD_HINT="~/${SKILL_MD_HINT#"$HOME"/}" ;;
esac

echo
echo "✓ Dialect file written to: $OUTPUT_PATH"
echo
echo "Next steps:"
echo "  1. Review the file and fill in any _(italicized placeholders)_"
echo "  2. Add a pointer in your project's CLAUDE.md (or equivalent):"
echo "     | Commit conventions (universal) | $SKILL_MD_HINT |"
echo "     | Commit dialect (project)       | docs/references/COMMIT.md       |"
echo "  3. Commit the dialect file:"
echo "     git add $OUTPUT_PATH"
echo "     git commit -m 'docs(refs): add commit dialect (extends principled-git-commit universal layer)'"
