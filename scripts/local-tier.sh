#!/usr/bin/env bash
# Print whether a skill may offer/run a local OpenCode model, or verify readiness with --preflight.
# AGENT_LOCAL_TIER=1 → on (requires AGENT_LOCAL_MODEL=<provider>/<model>). Unset or anything else → off.
# Optional: AGENT_LOCAL_AGENT (default: local-worker), OPENCODE_CONFIG (default: ~/.config/opencode/opencode.json).
# Skills call it at load time:  !`bash "${CLAUDE_SKILL_DIR}/../../scripts/local-tier.sh"`
# Preflight before a run:       bash "${CLAUDE_SKILL_DIR}/../../scripts/local-tier.sh" --preflight [model]

set -uo pipefail

agent="${AGENT_LOCAL_AGENT:-local-worker}"
config="${OPENCODE_CONFIG:-$HOME/.config/opencode/opencode.json}"

if [ "${1:-}" = "--preflight" ]; then
  model="${2:-${AGENT_LOCAL_MODEL:-}}"

  if ! command -v opencode >/dev/null 2>&1; then
    echo "local-preflight: opencode CLI not found on PATH" >&2
    exit 1
  fi

  if [ -z "$model" ]; then
    echo "local-preflight: AGENT_LOCAL_MODEL is unset (expected <provider>/<model>)" >&2
    exit 1
  fi

  if ! opencode models 2>/dev/null | grep -Fxq "$model"; then
    echo "local-preflight: model '$model' is not listed by 'opencode models' — configure it in $config" >&2
    exit 1
  fi

  # Verify the locked-down agent exists so --auto enforces git-write denies.
  if ! opencode debug agents 2>/dev/null | python3 -c '
import json, sys
target = sys.argv[1]
try:
    agents = json.load(sys.stdin)
except Exception:
    sys.exit(2)
sys.exit(0 if any(a.get("id") == target for a in agents) else 1)
' "$agent"; then
    echo "local-preflight: OpenCode agent '$agent' not found — add it under \"agents\" in $config so --auto enforces git-write denies" >&2
    exit 1
  fi

  # Dynamically read provider baseURL from local opencode.json for a 2s reachability check.
  provider="${model%%/*}"
  base_url=""
  if [ -r "$config" ]; then
    base_url=$(python3 -c '
import json, sys
cfg_path, provider = sys.argv[1], sys.argv[2]
try:
    cfg = json.load(open(cfg_path, encoding="utf-8"))
    url = cfg.get("provider", {}).get(provider, {}).get("options", {}).get("baseURL", "")
    if isinstance(url, str):
        print(url.rstrip("/"))
except Exception:
    pass
' "$config" "$provider")
  fi

  endpoint="unchecked"
  if [ -n "$base_url" ]; then
    if curl -sf --max-time 2 "${base_url}/models" >/dev/null 2>&1; then
      endpoint="reachable"
    else
      echo "local-preflight: provider '$provider' endpoint is unreachable (2s timeout)" >&2
      exit 1
    fi
  fi

  echo "OK model=$model agent=$agent endpoint=$endpoint"
  exit 0
fi

if [ "${AGENT_LOCAL_TIER:-0}" = 1 ]; then
  if [ -n "${AGENT_LOCAL_MODEL:-}" ]; then
    echo "Local tier: on (AGENT_LOCAL_TIER=1, model: ${AGENT_LOCAL_MODEL}, agent: ${agent}). Offer local routes where this skill says to."
  else
    echo "Local tier: on (AGENT_LOCAL_TIER=1), but AGENT_LOCAL_MODEL is unset. Ask the user to set AGENT_LOCAL_MODEL=<provider>/<model> before running a local route."
  fi
else
  echo "Local tier: off (set AGENT_LOCAL_TIER=1 and AGENT_LOCAL_MODEL=<provider>/<model> to enable). Do not offer or run local routes unless the user named a local route in this request, and report Local as \`off\`."
fi
