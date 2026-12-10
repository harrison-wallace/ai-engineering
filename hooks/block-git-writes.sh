#!/usr/bin/env bash
# PreToolUse hook for Claude Code / Grok Build (matcher: Bash).
# Blocks mutating git commands (add, commit, push, rebase, reset, cherry-pick, merge, tag)
# so version-control writes stay manual per AGENTS.md §4.
# Exit 2 blocks the tool call and returns stderr to the model.
# Escape hatch: set ALLOW_GIT_WRITES=1 in the command or environment when explicitly authorised.
set -euo pipefail

[ "${ALLOW_GIT_WRITES:-0}" = "1" ] && exit 0

payload=$(cat)
if command -v jq >/dev/null 2>&1; then
  cmd=$(printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null || true)
elif command -v python3 >/dev/null 2>&1; then
  cmd=$(printf '%s' "$payload" | python3 -c 'import json,sys; d=json.load(sys.stdin); print((d.get("tool_input") or {}).get("command",""))' 2>/dev/null || true)
else
  echo "block-git-writes: neither jq nor python3 found; failing closed." >&2
  exit 2
fi

[ -z "$cmd" ] && exit 0

# Allow explicit opt-in prefix in the command itself when the user authorised it.
if printf '%s' "$cmd" | grep -qE '(^|[[:space:];&|])ALLOW_GIT_WRITES=1[[:space:]]'; then
  exit 0
fi

# Strip quoted string payloads? No — keep simple and inspect command segments separated by
# shell control operators (;, &&, ||, |, newline) so `git log --grep="git push"` does not match,
# while `cd repo && git -C foo commit -m x` does.
blocked=$(printf '%s\n' "$cmd" | python3 -c '
import re, sys

cmd = sys.stdin.read()
# Split on unquoted shell operators/newlines; fallback regex if quotes are unbalanced.
segments = re.split(r"(?:&&|\|\||[;\n|])", cmd)
# Match: optional env/wrappers, git, optional global flags (-C dir, -c k=v, --git-dir=..., etc.), then a mutating subcommand.
pat = re.compile(
    r"^\s*(?:[A-Za-z_][A-Za-z0-9_]*=\S+\s+)*"
    r"(?:command\s+|env\s+)?"
    r"(?:/\S*/)?git\s+"
    r"(?:(?:-[Cc]\s+\S+|-[cC]\S+|--git-dir(?:=\S+|\s+\S+)|--work-tree(?:=\S+|\s+\S+)|--no-pager|-p|--paginate|--bare|--literal-pathspecs)\s+)*"
    r"(add|commit|push|rebase|reset|cherry-pick|merge|am)\b"
)
# Also block `git tag` when creating/deleting (allow read-only `git tag`, `git tag -l/--list`, `git tag --sort=...`).
tag_pat = re.compile(
    r"^\s*(?:[A-Za-z_][A-Za-z0-9_]*=\S+\s+)*"
    r"(?:command\s+|env\s+)?"
    r"(?:/\S*/)?git\s+"
    r"(?:(?:-[Cc]\s+\S+|-[cC]\S+|--git-dir(?:=\S+|\s+\S+)|--work-tree(?:=\S+|\s+\S+)|--no-pager)\s+)*"
    r"tag\b(.*)$"
)

for seg in segments:
    m = pat.search(seg)
    if m:
        print(m.group(1))
        sys.exit(0)
    tm = tag_pat.search(seg)
    if tm:
        rest = tm.group(1).strip()
        if rest and not re.match(r"^(?:-[lLn]\b|--list\b|--sort=\S+|--contains\b|--no-contains\b|--merged\b|--no-merged\b)", rest):
            print("tag")
            sys.exit(0)
' 2>/dev/null || true)

if [ -n "$blocked" ]; then
  echo "Blocked by hooks/block-git-writes.sh: 'git $blocked' is a mutating git operation. The owner runs git writes manually (AGENTS.md §4). Ask the owner before running git writes." >&2
  exit 2
fi

exit 0
