#!/usr/bin/env bash
# SessionStart hook for Claude Code (registered in .claude/settings.json).
# Runs the read-only session start checks of AGENTS.md section 1 before the
# user types anything, shows the result to the user (systemMessage) and hands
# it plus docs/Handoff.md to the agent (additionalContext).
# Never changes anything: no pull, no copy, no commit.

cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0

json_escape() {
  # Escape a string for use inside a JSON string literal.
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\t/\\t/g' -e 's/\r//g' | awk 'BEGIN{ORS=""} NR>1{print "\\n"} {print}'
}

msg="━━━━━ packfewbits session start (AGENTS.md) ━━━━━"

# Keybindings: does Enter submit or insert a newline?
kb="$HOME/.claude/keybindings.json"
tpl="tools/claude/keybindings.json"
if [ ! -f "$kb" ]; then
  kb_state="MISSING"
  msg="$msg
  ⚠️ KEYBINDINGS: ~/.claude/keybindings.json missing -> Enter SUBMITS immediately."
elif cmp -s "$kb" "$tpl"; then
  kb_state="INSTALLED (identical to template)"
  msg="$msg
  ✅ KEYBINDINGS: Enter = newline, Ctrl+X then S = submit (Ctrl+Enter only in some terminals)."
else
  kb_state="PRESENT BUT DIFFERENT from template"
  msg="$msg
  ⚠️ KEYBINDINGS: ~/.claude/keybindings.json differs from the template -> check what Enter does."
fi

# Git: fetch, behind/ahead, local changes.
if git fetch --quiet 2>/dev/null; then
  behind=$(git rev-list --count HEAD..@{u} 2>/dev/null || echo "?")
  ahead=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo "?")
  fetch_state="ok"
else
  behind="?"; ahead="?"; fetch_state="FAILED (offline?)"
fi
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
changes=$(git status --porcelain 2>/dev/null)
nchanges=$(printf '%s' "$changes" | grep -c . || true)

git_icon="✅"
{ [ "$behind" != "0" ] || [ "$nchanges" != "0" ]; } && git_icon="⚠️"
msg="$msg
  $git_icon GIT: branch $branch, fetch $fetch_state, behind $behind, ahead $ahead, local changes $nchanges."
[ "$behind" != "0" ] && [ "$behind" != "?" ] && msg="$msg
  ⚠️ Local branch is behind origin -> agent will ask about git pull --ff-only."
msg="$msg
  ➜ Agent reads AGENTS.md + docs/Handoff.md and confirms with your first message."

ctx="SessionStart hook results (AGENTS.md section 1, already run by the hook):
- keybindings: $kb_state
- git: branch $branch, fetch $fetch_state, behind origin by $behind, ahead by $ahead
- local changes (git status --porcelain):
${changes:-  (none)}

Mandatory: with your FIRST reply in this session, whatever the user's message says, do the session start report of AGENTS.md section 1 (confirm AGENTS.md was read, state how Enter works, summarize the hand-off, ask the open questions such as pull or keybindings copy).

Contents of docs/Handoff.md:
$(cat docs/Handoff.md 2>/dev/null)"

printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' \
  "$(json_escape "$msg")" "$(json_escape "$ctx")"
