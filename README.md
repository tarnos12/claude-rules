# claude-rules

Reusable Claude Code project-starter kit — **the single source of truth for my
personal working rules**, the operating manual, the agent-teams feature
reference, a PROJECT.md example, and the settings that turn agent teams on. Kept
here (public) so any session, including **cloud / remote** ones that can't see
a local `~/.claude/`, can pull them from git with no auth.

## What each kind of session can see

| Where Claude runs | What it loads |
|---|---|
| **This PC / another PC** | that PC's `~/.claude/` (CLAUDE.md, settings, memory) + the repo's committed files |
| **Cloud / remote** | **only what's committed in the repo** (CLAUDE.md, `.claude/rules/`, `.claude/settings.json`) |

**Only committed repo files reach every session.** So: rules live here, a
synced copy is committed into every project, and local memory is scratch for
one machine — a real rule gets moved into a repo.

## What's in here (and where each file goes in a real project)

| File in this repo | What it is | Where it goes |
|---|---|---|
| **`RULES.md`** | **Canonical personal workflow rules** (git/PR/merge, HANDOFF.md, verify + test link, safety, style). The ONLY place to edit them. | synced automatically to every repo's **`.claude/rules/personal-workflow.md`** (commit it) and imported by each PC's `~/.claude/CLAUDE.md` |
| **`scripts/sync-rules.sh`** | Pulls this clone and overwrites the repo's `.claude/rules/personal-workflow.md` when it differs. Run by the SessionStart hook. | stays here |
| **`CLAUDE.md`** | The **operating manual** — the agent-team orchestrator guide (3 rules, audit protocol, readiness gate, roster bench). Project-agnostic; points to RULES.md for the general rules. | the new project's **repo root**, as `CLAUDE.md` |
| **`AGENT_TEAMS.md`** | The Claude Code agent-teams **feature reference** — enabling, inter-agent messaging, the shared task list, limits. The *mechanics* to CLAUDE.md's *methodology*. | the new project's **repo root** (next to CLAUDE.md) |
| **`.claude/settings.json`** | Turns agent teams on for every session (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`). Committed per repo because cloud sessions don't read `~/.claude/settings.json`. | the new project's **`.claude/`** |
| **`templates/PROJECT.md`** | An **example** of a generated `PROJECT.md` (real project). Reference only — see below. | — (don't copy verbatim) |

> **Why CLAUDE.md, not README, is the entry point Claude reads:** Claude Code
> **auto-loads a repo-root `CLAUDE.md`** (and every `.claude/rules/*.md`) as
> standing instructions at the start of every session. It does **not**
> auto-load `README.md` — README is for humans.

## Set up a PC (once per machine)

1. Clone this repo to `~/.claude/claude-rules`:
   `git clone https://github.com/tarnos12/claude-rules.git ~/.claude/claude-rules`
   (the hook below also does this automatically if it's missing).
2. Make `~/.claude/CLAUDE.md` a thin file that imports the rules:
   ```
   @~/.claude/claude-rules/RULES.md
   ```
3. Add the SessionStart hook to `~/.claude/settings.json`:
   ```json
   "hooks": { "SessionStart": [ { "hooks": [ {
     "type": "command", "shell": "bash", "timeout": 30,
     "command": "R=\"$HOME/.claude/claude-rules\"; [ -d \"$R/.git\" ] || git clone -q https://github.com/tarnos12/claude-rules.git \"$R\" >/dev/null 2>&1; [ -f \"$R/scripts/sync-rules.sh\" ] && bash \"$R/scripts/sync-rules.sh\"; true"
   } ] } ] }
   ```

Every session then pulls the latest rules and refreshes the project's copy;
when the copy changes, Claude is told to commit it.

## Start a new project

1. **Copy `CLAUDE.md`, `AGENT_TEAMS.md`, and `.claude/settings.json`** into the
   new repo (root, root, and `.claude/` respectively). No edits — they're generic.
   `.claude/rules/personal-workflow.md` appears on the first local session (hook) —
   commit it.
2. **Author `GDD.md`** at the repo root — the design authority: goal, scope,
   architecture, staged roadmap with a testable exit criterion per phase. This is
   the only file that's truly unique to the project.
3. **`PROJECT.md` is generated, not copied.** On the first session the lead
   distills `GDD.md` into a team-facing `PROJECT.md` (goal, stack, constraints,
   module→ownership map, roster, milestone exit criteria) — **once**. After that
   it's the source of truth and isn't regenerated unless you ask. Model it on
   [`templates/PROJECT.md`](templates/PROJECT.md).

So a live project's root ends up with: `CLAUDE.md`, `AGENT_TEAMS.md`, `GDD.md`,
`PROJECT.md`, `HANDOFF.md`, `.claude/settings.json` and
`.claude/rules/personal-workflow.md`.

## The habit that ties it together

**Keep the project's status current — update it in the same commit as every
completed task** (in `HANDOFF.md` at the repo root, linked from `PROJECT.md`). That one habit
lets any session — a different Claude instance, a cloud agent, or you weeks later
— resume cold without re-deriving context.
