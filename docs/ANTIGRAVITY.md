# Using these skills with Antigravity (Gemini)

This repo's skills are authored for Claude Code, and work in Google Antigravity (`agy` CLI, IDE, and app) with two machine-local config files and no duplication.

## 1. Register the skills folder

Create `~/.gemini/config/skills.json` pointing at your clone of this repo:

```json
{
  "entries": [
    { "path": "~/git/ai-engineering/skills" }
  ]
}
```

- Antigravity scans the directory one level deep and picks up new skills automatically at the next session start (or `/skills reload`).
- Relative links between skills (`../summarise/SKILL.md`, `../../scripts/...`) keep working because the repo layout is preserved.
- Use `"exclude": ["..."]` on the entry if you want to omit specific skills.

## 2. Add the global compatibility rule

Create `~/.gemini/config/rules/ai-engineering-compat.md` with `trigger: always_on` so Antigravity translates Claude Code syntax on the fly without modifying the shared skills:

```markdown
---
trigger: always_on
---

# ai-engineering Skills Compatibility (Antigravity / Gemini)

Skills loaded from `~/git/ai-engineering/skills` are authored for Claude Code and work in Antigravity with these translations:

## Subagent and model routing
Translate Claude Code `Agent(...)` calls to `invoke_subagent`:
- `subagent_type: Explore` (read-only) → `TypeName: "research"`
- `subagent_type: general-purpose` (read/write) → `TypeName: "self"`
- `model: haiku` → `Model: "flash_lite"` (or `"flash"` if reasoning is needed)
- `model: sonnet` → `Model: "flash"` (or `"inherit"`)
- `model: opus` or judge-tier (`fable-tier.sh`) → `Model: "pro"` (or `"inherit"`)
- Ignore Claude-only `effort` arguments; `invoke_subagent` has no effort parameter.
- Never run `/effort` or `/model`.

## Load-time shell snippets and paths
Antigravity does not preprocess `` !`...` `` snippets or set `$CLAUDE_SKILL_DIR` when reading a `SKILL.md`:
- `fable-tier.sh`: skip running it and use the judge-tier mapping (`Model: "pro"` or `"inherit"`).
- `grok-tier.sh`: resolve `${CLAUDE_SKILL_DIR}/../../scripts/grok-tier.sh` relative to the skill's actual path and run it if needed, or check `CLAUDE_GROK_TIER=1` and `command -v grok`.
- `local-tier.sh`: resolve `${CLAUDE_SKILL_DIR}/../../scripts/local-tier.sh` relative to the skill's actual path and run it (and `--preflight` before a local route), or check `AGENT_LOCAL_TIER=1` and `AGENT_LOCAL_MODEL`.
- `<skill-dir>`: use the directory containing the `SKILL.md` you read.
- `<scratchpad>`: use this conversation's scratch directory (`<appDataDir>/brain/<conversation-id>/scratch/`).

## Trigger hygiene
- Respect `disable-model-invocation: true` in a skill's YAML frontmatter: only run those skills when the user explicitly invokes or asks for them.
- Where a skill checks `CLAUDE.md`, also check `GEMINI.md` and `AGENTS.md`.
```

## Skill-specific notes

Most skills run as-is once steps 1 and 2 are in place. Four skills have host-aware behavior built in:

- **`reflect`**: `skills/reflect/digest.sh` auto-detects both Claude Code (`~/.claude/projects/*/<id>.jsonl`) and Antigravity (`<appDataDir>/brain/<id>/.system_generated/logs/transcript.jsonl`) JSONL transcripts.
- **`list-skills`**: `skills/list-skills/scripts/list.py --host antigravity` scans repo `.agents/skills` / `.agents/skills.json`, `~/.gemini/config/skills` / `skills.json`, and `~/.agents/skills`.
- **`delegate`**: includes an Antigravity host note mapping routes to `invoke_subagent` tiers (`flash_lite`, `flash`, `pro`), `grok`, `local` (via headless `opencode run`), or headless `claude -p`.
- **`bump-version`**: checks `.agents/skills/*/SKILL.md` alongside `.claude/skills/*/SKILL.md` for repo-local release skills, and reads `GEMINI.md` alongside `CLAUDE.md` and `AGENTS.md`.
