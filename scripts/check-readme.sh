#!/usr/bin/env bash
# Check that README.md and skills/ agree and satisfy structural rules from AGENTS.md:
# - skills badge count matches skills/ folders
# - one README table row per skill, no rows for missing skills, rows <= 300 chars
# - frontmatter `name` matches folder, `description` <= 1,024 chars, no `model:` in frontmatter
# - SKILL.md <= 500 lines
# - references/ nested <= 1 level deep, and references/*.md > 100 lines start with `## Contents`
#
# Usage: scripts/check-readme.sh [--staged]   (exit 1 on any mismatch). Read-only.
#   --staged  check what the next commit holds (the index), not the working tree.
#             The pre-commit hook uses this.
set -uo pipefail
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)" || exit 1

staged=0
[ "${1:-}" = "--staged" ] && staged=1
# readf <path>: print a file from the index (--staged) or the working tree.
readf() { if [ "$staged" = 1 ]; then git show ":$1" 2>/dev/null; else cat "$1" 2>/dev/null; fi; }

fail=0
err() { echo "check-readme: $*" >&2; fail=1; }

if [ "$staged" = 1 ]; then
  skills=$(git ls-files 'skills/*/SKILL.md' | grep -E '^skills/[^/]+/SKILL.md$' | sed -E 's|^skills/([^/]+)/SKILL.md$|\1|' | sort)
else
  skills=$(find skills -mindepth 2 -maxdepth 2 -name SKILL.md -printf '%h\n' | sed 's|^skills/||' | sort)
fi
readme=$(readf README.md)
[ -n "$readme" ] || { echo "check-readme: README.md not found" >&2; exit 1; }
count=$(printf '%s\n' "$skills" | grep -c .)

badge=$(printf '%s\n' "$readme" | grep -oE 'badge/skills-[0-9]+-' | grep -oE '[0-9]+' || true)
[ -n "$badge" ] || err "no skills badge found in README.md"
[ -z "$badge" ] || [ "$badge" = "$count" ] || err "badge says $badge skills, skills/ has $count"

rows=$(printf '%s\n' "$readme" | grep -oE '^\| \[[^]]+\]\(skills/[^/)]+/SKILL\.md\)' | sed -E 's|.*\(skills/([^/]+)/.*|\1|' | sort)
for s in $(comm -23 <(printf '%s\n' "$skills") <(printf '%s\n' "$rows" | sort -u)); do
  err "skills/$s has no README table row"
done
for s in $(comm -13 <(printf '%s\n' "$skills") <(printf '%s\n' "$rows" | sort -u)); do
  err "README row links skills/$s, which does not exist$([ "$staged" = 1 ] && echo " in the index (not staged?)")"
done
for s in $(printf '%s\n' "$rows" | uniq -d); do
  err "skills/$s has more than one README table row"
done

# Each row is a short hook. The detail lives in the skill's SKILL.md (AGENTS.md).
while IFS= read -r line; do
  [ -n "$line" ] || continue
  name=$(printf '%s' "$line" | sed -E 's/^\| \[([^]]+)\].*/\1/')
  cell=$(printf '%s' "$line" | sed -E 's/^\| \[[^]]+\]\(skills\/[^)]+\) \| //; s/ \|[[:space:]]*$//')
  [ "${#cell}" -le 300 ] || err "skills/$name README row is ${#cell} characters, over 300"
done <<< "$(printf '%s\n' "$readme" | grep -E '^\| \[[^]]+\]\(skills/[^/)]+/SKILL\.md\)' || true)"

# Deterministic structural checks on every SKILL.md and references/ file (AGENTS.md).
py_errors=$(python3 - "$staged" "$skills" <<'PY'
import os, re, subprocess, sys

staged = sys.argv[1] == "1"
skills = [s for s in sys.argv[2].splitlines() if s.strip()]

def read_file(path):
    if staged:
        p = subprocess.run(["git", "show", f":{path}"], capture_output=True, text=True)
        return p.stdout if p.returncode == 0 else None
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return None

if staged:
    p = subprocess.run(["git", "ls-files", "skills/*/references/*"], capture_output=True, text=True)
    ref_files = [l for l in p.stdout.splitlines() if l.endswith(".md")]
else:
    ref_files = []
    for root, _, files in os.walk("skills"):
        for fn in sorted(files):
            if fn.endswith(".md") and "/references" in root.replace("\\", "/"):
                ref_files.append(os.path.join(root, fn).replace("\\", "/"))

errors = []
for s in skills:
    path = f"skills/{s}/SKILL.md"
    text = read_file(path)
    if text is None:
        errors.append(f"{path} could not be read")
        continue
    lines = text.splitlines()
    if len(lines) > 500:
        errors.append(f"{path} is {len(lines)} lines, over 500")
    m = re.match(r"^---\n(.*?)\n---", text, re.S)
    if not m:
        errors.append(f"{path} is missing YAML frontmatter")
        continue
    fm = m.group(1)
    nm = re.search(r"^name:\s*(.+)$", fm, re.M)
    name_val = nm.group(1).strip().strip("\"'") if nm else "<missing>"
    if name_val != s:
        errors.append(f"{path} has name '{name_val}', expected '{s}'")
    if re.search(r"^model:\s*", fm, re.M):
        errors.append(f"{path} sets 'model:' in frontmatter (invalidates prompt cache)")
    dm = re.search(r"^description:\s*(?:[>|]-?\s*\n((?:[ \t]+.*\n?)+)|(.+))", fm, re.M)
    if dm:
        desc = re.sub(r"\s+", " ", (dm.group(1) or dm.group(2))).strip().strip("\"'")
        if len(desc) > 1024:
            errors.append(f"{path} description is {len(desc)} characters, over 1024")
    else:
        errors.append(f"{path} is missing frontmatter description")

for rf in sorted(ref_files):
    parts = rf.split("/")
    # Expected: skills/<name>/references/<file>.md (4 parts)
    if len(parts) > 4:
        errors.append(f"{rf} is nested deeper than one level under references/")
    content = read_file(rf)
    if content is None:
        continue
    rlines = content.splitlines()
    if len(rlines) > 100 and not any(l.strip() == "## Contents" for l in rlines[:25]):
        errors.append(f"{rf} is {len(rlines)} lines (over 100) and lacks a '## Contents' heading")

for e in errors:
    print(e)
PY
)

if [ -n "$py_errors" ]; then
  while IFS= read -r e; do
    [ -n "$e" ] && err "$e"
  done <<< "$py_errors"
fi

[ "$fail" = 0 ] && echo "check-readme: ok ($count skills$([ "$staged" = 1 ] && echo ", staged"))"
exit "$fail"
