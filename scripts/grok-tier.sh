#!/usr/bin/env bash
# Print whether a skill may run the headless `grok` CLI on its own.
# CLAUDE_GROK_TIER=1 → on. Unset or anything else → off, to save Grok usage.
# Skills call it at load time:  !`bash "${CLAUDE_SKILL_DIR}/../../scripts/grok-tier.sh"`
if [ "${CLAUDE_GROK_TIER:-0}" = 1 ]; then
  echo "Grok tier: on (CLAUDE_GROK_TIER=1). Run Grok where this skill says to."
else
  echo "Grok tier: off (set CLAUDE_GROK_TIER=1 to enable). Do not run \`grok\` unless the user named a Grok route in this request. Take the same path as when Grok is not installed, and report Grok as \`off\`."
fi
