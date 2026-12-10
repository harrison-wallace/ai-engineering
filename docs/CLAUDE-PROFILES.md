# Multiple Claude Code Profiles

Claude Code keeps all of its per-user state in one config directory — `~/.claude`
by default. Pointing the `CLAUDE_CONFIG_DIR` environment variable at a different
directory gives you a completely separate **profile**: its own settings, login,
skills, agents, commands, history, and memory. Useful for separating work contexts
(e.g. personal vs. client vs. experimental) or different accounts.

## What a profile contains

Each config directory holds, among other things:

```
<config-dir>/
  settings.json    permissions, env, hooks, model preferences
  skills/          personal Agent Skills
  agents/          personal subagents
  commands/        personal slash commands
  projects/        per-project history and memory
  .credentials     login/auth state
```

Nothing is inherited between profiles — a profile that isn't `~/.claude` does
**not** fall back to `~/.claude` for skills, settings, or anything else.

## Setting up a new profile

1. Pick a directory name, conventionally a suffixed sibling of the default:

   ```bash
   mkdir -p ~/.claude-<profile>
   ```

2. Add a shell alias so launching it is one word (in `~/.bashrc` / `~/.zshrc`):

   ```bash
   alias claude-<profile>='CLAUDE_CONFIG_DIR=$HOME/.claude-<profile> claude'
   ```

3. Run `claude-<profile>` and log in. First run creates the directory structure
   and stores auth for that profile only.

4. Configure it independently: `/config`, `/permissions`, and `settings.json`
   edits all apply to the active profile's directory.

Plain `claude` (no alias) keeps using `~/.claude`.

## Checking which profile a session is using

Inside a session, the environment tells you:

```bash
echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
```

## Sharing skills across profiles

Because profiles don't inherit from each other, anything you want everywhere must
be installed into **each** profile's directory. Keep the canonical copy in this
repo and symlink it into every profile directly — see
[Install](../README.md#install) in the README, including the rule that a link never
chains through another profile's link.

## Gotchas

- **Logins are separate** — each new profile needs its own `/login`.
- **Settings drift** — permissions or hooks added in one profile don't propagate;
  either repeat them or keep a shared fragment you copy into each `settings.json`.
- **Skills lists load at session start** — after symlinking a new skill into a
  profile, it appears the next time that profile starts a session.
- **Scripts and CI** — anything invoking `claude` non-interactively uses whatever
  `CLAUDE_CONFIG_DIR` is (or isn't) set in that environment; export it explicitly
  if a script must run under a specific profile.

## Recommended user-level `CLAUDE.md` (subagent routing)

Keep repo `AGENTS.md` files harness-agnostic so they work cleanly across Claude Code, Antigravity,
Grok Build, OpenCode, and GitHub Copilot CLI. Put Claude-specific subagent routing in each
profile's `~/.claude/CLAUDE.md` (which loads alongside every repo's `AGENTS.md`):

```markdown
## Subagent Model Routing

- Name `model` on every Agent call, and `effort` on every call except a Haiku read (uses default).
  Do not run `/model` or `/effort` to switch the session for one subtask.
- Route by job:
  - Find files, search code, read logs, summarise: `haiku` (default effort).
  - Repeated review, investigation, research, drafting: `sonnet` `medium`.
  - Well-scoped edit with a check: `sonnet` `medium` (`high` only if the check fails).
  - One judgement in a fresh context (synthesis, final review, contrarian): `opus` `high`, or
    `fable` `medium` when `CLAUDE_FABLE_TIER=1` (fall back to `opus` `high` on failure).
  - Code edits and judgement calls needing this conversation: main session.
- Prefer Fable `medium` over Opus `xhigh`/`max` unless an eval beats it.
- Name `model: haiku` explicitly on `Explore` calls (otherwise Explore uses the main model).
- On Amazon Bedrock, Google Cloud, and Microsoft Foundry, `haiku` can resolve to an older model;
  use the full model ID there.
```

## Deterministic guardrails (hooks and permissions)

`AGENTS.md` prose is advisory. Where a harness supports deterministic enforcement, back up §4
Boundaries in config:

### Claude Code and Grok Build (`settings.json`)

Wire [hooks/block-git-writes.sh](../hooks/block-git-writes.sh) as a `PreToolUse` hook and add
`permissions.deny` rules in `<config-dir>/settings.json` (and turn on `/sandbox` for OS-level
file and network isolation):

```json
{
  "permissions": {
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)",
      "Read(./secrets/**)",
      "Bash(git push *)"
    ]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "$HOME/git/ai-engineering/hooks/block-git-writes.sh"
          }
        ]
      }
    ]
  }
}
```

### OpenCode (`opencode.json`)

OpenCode does not execute Claude Code `settings.json` hooks; enforce equivalent boundaries with
`permission` rules in `~/.config/opencode/opencode.json` (or per-repo `opencode.json`), such as
setting `"bash"` patterns for `git commit*` / `git push*` and sensitive paths to `"ask"` or
`"deny"`. GitHub Copilot CLI and Antigravity rely on the §4 prose boundaries in `AGENTS.md` plus
their own approval prompts.
