#!/usr/bin/env bash
# Sync the canonical RULES.md into the current project repo.
# Run by the SessionStart hook in ~/.claude/settings.json on every PC:
#   1. fast-forward the local claude-rules clone (so this PC has the latest rules)
#   2. overwrite <repo>/.claude/rules/personal-workflow.md if it differs
# Output on stdout is shown to Claude at session start, so a changed copy gets
# noticed and committed (committing it is what makes cloud sessions see it).
# Never fails the session: every error is swallowed.

RULES_DIR="${CLAUDE_RULES_DIR:-$HOME/.claude/claude-rules}"
SRC="$RULES_DIR/RULES.md"

git -C "$RULES_DIR" pull --ff-only -q >/dev/null 2>&1 || true
[ -f "$SRC" ] || exit 0

DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
ROOT="$(git -C "$DIR" rev-parse --show-toplevel 2>/dev/null)" || exit 0
RULES_ROOT="$(git -C "$RULES_DIR" rev-parse --show-toplevel 2>/dev/null)"
[ "$ROOT" = "$RULES_ROOT" ] && exit 0   # don't copy into the rules repo itself

DEST="$ROOT/.claude/rules/personal-workflow.md"
if ! cmp -s "$SRC" "$DEST" 2>/dev/null; then
  mkdir -p "$(dirname "$DEST")" && cp "$SRC" "$DEST" &&
    echo "claude-rules: .claude/rules/personal-workflow.md was updated from RULES.md — commit it (with the task's next commit) so cloud sessions get the current rules."
fi
exit 0
