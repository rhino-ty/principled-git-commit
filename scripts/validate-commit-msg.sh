#!/usr/bin/env bash
# validate-commit-msg.sh — lint a commit message against the mechanical rules in SKILL.md
#
# Usage:
#   validate-commit-msg.sh <message-file>           # most common: .git/COMMIT_EDITMSG
#   validate-commit-msg.sh --stdin                  # reads message from stdin
#
# Exit codes:
#   0   no errors (warnings, if any, are printed to stderr)
#   1   message has errors (commit should be aborted)
#   2   usage error
#
# Warnings exit 0 because git aborts the commit on any non-zero commit-msg
# hook exit, so a warning that exits 2 would block the commit it calls allowed.
#
# Use as a team commit-msg hook: copy this file into the repository (so every
# clone has it, whether or not the skill is installed) and point git at it:
#   mkdir -p .githooks && cp <skill folder>/scripts/validate-commit-msg.sh .githooks/commit-msg
#   chmod +x .githooks/commit-msg && git config core.hooksPath .githooks
# Each clone runs the `git config` line once. A hook is bypassed by --no-verify,
# so enforce in CI as well if the rule matters.
#
# Messages git writes itself are skipped, as commitlint skips them by default:
# Merge ..., Revert "...", Reapply "...", fixup! / squash! / amend!, Automatic merge,
# and a bare version subject such as `1.2.3` (what `npm version` writes).
#
# What it checks:
#   Subject (SKILL.md §1.1):
#     - length: warn > 100, error > 120
#     - format: type(scope)!: summary. Kernel `path/sub: ...`, `[Component] ...` / `[기능] ...`,
#       Jira `ABC-123: ...` and Mozilla `Bug 123 - ...` are warnings (§1.4)
#     - type outside the Conventional Commits / commitlint list: warning
#     - lowercase summary (warning: a leading proper noun is legal)
#     - no trailing `.` or `?`
#     - mood: warns on a past or progressive first word (added, adding, was, were, ...)
#     - vague one-word summaries (wip, fix, update, misc, ...)
#   Body (§1.2):
#     - blank line after the subject
#     - `## ` markdown headers: warning
#     - length: warn > 80 lines, error > 100
#     - pasted secret values: `password=...`, `api_key: "..."`, `Bearer <token>`
#   Trailers (§5):
#     - `BREAKING CHANGE:` / `BREAKING-CHANGE:` sits in a trailer block that
#       follows a blank line
#
# It cannot check atomicity, a green build or whether the body explains why.
# The mood check is a first-word heuristic, so it warns and never errors.

set -euo pipefail

# Locate the installed skill's SKILL.md for the verdict hint. Follow a
# symlinked hook so the hint points at the real file.
SELF="${BASH_SOURCE[0]}"
while [[ -L "$SELF" ]]; do
  LINK="$(readlink "$SELF")"
  if [[ "$LINK" == /* ]]; then SELF="$LINK"; else SELF="$(dirname "$SELF")/$LINK"; fi
done
SKILL_MD="$(cd "$(dirname "$SELF")/.." && pwd)/SKILL.md"
if [[ -f "$SKILL_MD" ]]; then
  RULES_HINT="See $SKILL_MD for the rules."
else
  RULES_HINT="Rules: https://github.com/rhino-ty/principled-git-commit/blob/main/SKILL.md"
fi

# ─── Color / TTY ──────────────────────────────────────────────────────
if [[ -t 2 ]]; then
  RED='\033[0;31m'
  YELLOW='\033[0;33m'
  GREEN='\033[0;32m'
  RESET='\033[0m'
else
  RED='' YELLOW='' GREEN='' RESET=''
fi

ERRORS=0
WARNINGS=0

err()  { printf "${RED}error${RESET}: %s\n" "$*" >&2; ERRORS=$((ERRORS+1)); }
warn() { printf "${YELLOW}warn${RESET}:  %s\n" "$*" >&2; WARNINGS=$((WARNINGS+1)); }

# ─── Read input ────────────────────────────────────────────────────────
if [[ "${1:-}" == "--stdin" ]]; then
  MSG=$(cat)
elif [[ -n "${1:-}" && -f "$1" ]]; then
  # Strip git's own comment lines ('# ...' or a bare '#') and everything below
  # the `commit -v` scissors line. A plain '^#' filter would also delete
  # '## ' markdown headers, so the header check below could never fire.
  MSG=$(awk '/^# -+ >8 -+$/ { exit } /^#( |$)/ { next } { print }' "$1")
else
  echo "Usage: validate-commit-msg.sh <message-file>  |  --stdin" >&2
  exit 2
fi

# Trim trailing whitespace on each line and leading / trailing blank lines
MSG=$(printf '%s\n' "$MSG" | sed -e 's/[[:space:]]*$//' | awk 'NF { started=1 } started' | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')

if [[ -z "$MSG" ]]; then
  err "commit message is empty"
  exit 1
fi

SUBJECT=$(printf '%s\n' "$MSG" | head -1)

# ─── Messages git generates itself (commitlint's default ignores) ─────
if printf '%s\n' "$SUBJECT" | grep -qE '^(Merge pull request|Merge branch |Merge tag |Merge remote-tracking branch|Merge .+ into |Merged .+ (in|into) |Merged PR |Automatic merge|Auto-merged .+ into |[Rr]evert |[Rr]eapply |(amend|fixup|squash)! )'; then
  printf "${GREEN}✓ skipped: git-generated message (merge / revert / fixup)${RESET}\n" >&2
  exit 0
fi
# A bare version subject (`1.2.3`, `v1.2.3`, `chore(release): 1.2.3`), as `npm version` writes
if printf '%s\n' "$SUBJECT" | grep -qE '^(chore(\([^)]+\))?: *)?v?[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$'; then
  printf "${GREEN}✓ skipped: version-bump message${RESET}\n" >&2
  exit 0
fi

LINE2=$(printf '%s\n' "$MSG" | sed -n '2p')
if [[ -n "$LINE2" ]]; then
  warn "line 2 is not blank — git treats the first paragraph as the subject; leave one blank line after it (§1.2)"
  BODY=$(printf '%s\n' "$MSG" | tail -n +2)
else
  BODY=$(printf '%s\n' "$MSG" | tail -n +3)
fi
SUBJECT_LEN=${#SUBJECT}

# ─── Subject ──────────────────────────────────────────────────────────

if (( SUBJECT_LEN > 120 )); then
  err "subject is ${SUBJECT_LEN} chars (>120) — split or trim (§1.1)"
elif (( SUBJECT_LEN > 100 )); then
  warn "subject is ${SUBJECT_LEN} chars (>100 recommended cap, §1.1)"
fi

# Format. Scope is any text without parens or spaces: sub-scopes keep component
# case (`packages/ui/Table`) and dialects may use non-ASCII scopes.
IS_CC=0
if printf '%s\n' "$SUBJECT" | grep -qE '^[a-z]+(\([^()[:space:]]+\))?!?: .+'; then
  IS_CC=1
  TYPE=$(printf '%s\n' "$SUBJECT" | sed -E 's/^([a-z]+).*/\1/')
  case "$TYPE" in
    feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert) ;;
    *) warn "type '${TYPE}' is not a Conventional Commits / commitlint type — fine only if the project dialect defines it (§2)" ;;
  esac
elif printf '%s\n' "$SUBJECT" | grep -qE '^[a-z][a-z0-9_-]*(/[a-z][a-z0-9_-]*)+: .+'; then
  warn "subject uses kernel-style format ('subsystem/path: ...') — fine if the repo uses it (§1.4)"
elif printf '%s\n' "$SUBJECT" | grep -qE '^\[[^]]+\] .+'; then
  warn "subject uses bracket-prefix format ('[Component] ...') — fine if the repo uses it (§1.4)"
elif printf '%s\n' "$SUBJECT" | grep -qE '^[A-Z]+-[0-9]+: .+'; then
  warn "subject uses Jira-id-prefix format ('ABC-1234: ...') — fine if the repo uses it (§1.4)"
elif printf '%s\n' "$SUBJECT" | grep -qE '^Bug [0-9]+ - .+'; then
  warn "subject uses Mozilla format ('Bug 1234 - ...') — fine if the repo uses it (§1.4)"
else
  err "subject does not match 'type(scope): summary' (§1.1). If this repo uses another house style, do not lint it with this script (§1.4)"
fi

# Trailing punctuation. The `!` after type/scope is the breaking-change marker.
LAST_CHAR="${SUBJECT: -1}"
if [[ "$LAST_CHAR" == "." || "$LAST_CHAR" == "?" ]]; then
  err "subject ends with '${LAST_CHAR}' — drop the trailing punctuation (§1.1)"
fi
if [[ "$LAST_CHAR" == "!" ]]; then
  err "subject ends with '!' — drop it ('!' belongs after type/scope as the breaking-change marker)"
fi

if (( IS_CC )); then
  SUMMARY=$(printf '%s\n' "$SUBJECT" | sed -E 's/^[^:]+: //')
else
  SUMMARY="$SUBJECT"
fi
FIRST_WORD=$(printf '%s\n' "$SUMMARY" | awk '{print tolower($1)}')
case "$FIRST_WORD" in
  added|adding|fixed|fixing|updated|updating|removed|removing|changed|changing|implemented|implementing|created|creating|refactored|refactoring|renamed|renaming|merged|merging|was|were)
    warn "summary starts with '${FIRST_WORD}' — use the imperative ('add', 'fix', 'update', ...) (§1.1)"
    ;;
esac

# Lowercase summary. Warn only: a leading proper noun (`Redis`) is legal and
# an all-caps word (`API`) is not flagged.
if (( IS_CC )) && printf '%s\n' "$SUMMARY" | grep -qE '^[A-Z][a-z]'; then
  warn "summary starts with a capital ('${SUMMARY%% *}') — lowercase unless it is a proper noun (§1.1)"
fi

case "$(printf '%s\n' "$SUMMARY" | tr '[:upper:]' '[:lower:]')" in
  wip|"work in progress"|fix|fixes|bug|update|updates|change|changes|improve|improvements|"misc updates"|misc|"various fixes"|"small changes"|cleanup|tweaks)
    err "summary is too vague — '${SUMMARY}' — name the concrete noun, function or file (§1.1)"
    ;;
esac

# ─── Body ─────────────────────────────────────────────────────────────

if [[ -n "$BODY" ]]; then
  if printf '%s\n' "$BODY" | grep -qE '^##[[:space:]]+'; then
    warn "body contains '## ' markdown headers — they show as literal '##' in 'git log'. Use plain 'Section:' labels (§1.2)"
  fi

  BODY_LINES=$(printf '%s\n' "$BODY" | wc -l | tr -d ' ')
  if (( BODY_LINES > 100 )); then
    err "body is ${BODY_LINES} lines (>100) — almost certainly two intents in one commit (§1.2)"
  elif (( BODY_LINES > 80 )); then
    warn "body is ${BODY_LINES} lines (>80) — usually a missed split (§1.2)"
  fi

  # Secrets — best-effort scan for a pasted value, not for the words.
  # Bodies of auth or config commits name `password` and `.env` all the time;
  # only `key=value`, `key: "value"` or a bearer token is a leak. An unquoted
  # `password: required` reads as prose, so it is left alone.
  if printf '%s\n' "$BODY" | grep -qiE '(password|passwd|api[_-]?key|secret[_-]?key|access[_-]?token)[[:space:]]*(=[[:space:]]*["'"'"']?|:[[:space:]]*["'"'"'])[^[:space:]"'"'"']{8,}|bearer[[:space:]]+[A-Za-z0-9._-]{20,}'; then
    err "body appears to contain a secret value (password= / api_key= / bearer token) — review and redact (§4.3)"
  fi
fi

# ─── Breaking-change trailer ──────────────────────────────────────────
# The BREAKING CHANGE line must sit in the last paragraph (the trailer block),
# which follows a blank line. Other trailers may come before it in that block.
if printf '%s\n' "$MSG" | grep -qE '^BREAKING[ -]CHANGE:'; then
  if ! printf '%s\n' "$MSG" | awk '
      /^$/ { blank_seen=1; in_block=0; next }
      { if (!in_block) { in_block=1; block_has_blank_before=blank_seen; all_trailers=1 } }
      !/^([A-Za-z][A-Za-z0-9-]*: |BREAKING CHANGE: |[[:space:]])/ { all_trailers=0 }
      /^BREAKING[ -]CHANGE:/ { found=1; ok=(block_has_blank_before && all_trailers) }
      END { exit (found && ok) ? 0 : 1 }'; then
    warn "BREAKING CHANGE: should start or sit in a trailer block after a blank line (§5)"
  fi
fi

# ─── Verdict ───────────────────────────────────────────────────────────

if (( ERRORS > 0 )); then
  printf "${RED}✗ ${ERRORS} error(s), ${WARNINGS} warning(s) — commit blocked${RESET}\n" >&2
  printf "  %s\n" "$RULES_HINT" >&2
  exit 1
elif (( WARNINGS > 0 )); then
  printf "${YELLOW}⚠ ${WARNINGS} warning(s) — commit allowed but consider revising${RESET}\n" >&2
  printf "  %s\n" "$RULES_HINT" >&2
  exit 0
else
  printf "${GREEN}✓ passes the mechanical checks (format, length, case, mood, headers, secrets)${RESET}\n" >&2
  exit 0
fi
