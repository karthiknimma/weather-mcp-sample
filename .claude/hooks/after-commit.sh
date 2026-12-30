#!/bin/bash
# Claude Code PostToolUse hook (see .claude/settings.json).
# After Claude commits a code change, ask Claude to bring the README and
# architecture diagram up to date. The stack-diagram skill is pinned in
# .diagram/install-skill.sh and only downloaded if it is missing.
command=$(jq -r '.tool_input.command // empty')
[[ $command =~ git[[:space:]]([^\;\&\|]*[[:space:]])?commit ]] || exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0

# Remember the last commit handled, so a failed commit doesn't trigger a repeat.
marker=$(git rev-parse --absolute-git-dir)/claude-after-commit
head=$(git rev-parse HEAD) || exit 0
last=$(cat "$marker" 2>/dev/null)
[ "$head" = "$last" ] && exit 0
echo "$head" >"$marker"

code=('*.py' requirements.txt .env.example ':(exclude).claude' ':(exclude).diagram')
if [ -n "$last" ] && git merge-base --is-ancestor "$last" "$head" 2>/dev/null; then
  range="$last..$head"
  changed=$(git diff --name-only "$last" "$head" -- "${code[@]}")
else
  range=$head
  changed=$(git diff-tree --root --no-commit-id --name-only -r "$head" -- "${code[@]}")
fi
[ -z "$changed" ] && exit 0

skill=""
.diagram/install-skill.sh >/dev/null 2>&1 ||
  skill=" The stack-diagram skill is missing and could not be installed (tell the user), so skip the diagram."

jq -n --arg skill "$skill" --arg range "$range" --arg changed "$changed" '{
  systemMessage: "Code committed: checking the README and diagram.",
  hookSpecificOutput: {
    hookEventName: "PostToolUse",
    additionalContext: ("Project hook: code was committed (" + $range + ")." + $skill + "\nChanged files:\n" + $changed + "\n\nBefore you finish, bring the docs up to date with these changes:\n1. Edit README.md only where it is now wrong or incomplete. Keep the diagram image at the top.\n2. If the architecture changed (components, connections, external services), edit .diagram/architecture.src.html following the stack-diagram skill. Keep each role caption to 20 characters or fewer. Then run python3 .diagram/render.py and look at docs/architecture.png to check it.\n3. If nothing needs changing, change nothing.\nLeave these edits uncommitted and tell the user what you changed.")
  }
}'
