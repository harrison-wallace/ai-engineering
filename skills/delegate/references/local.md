# Local OpenCode runbook

## Contents

- [1. Preflight and model](#1-preflight-and-model)
- [2. Locked-down OpenCode agent](#2-locked-down-opencode-agent)
- [3. Run](#3-run)
- [4. Troubleshooting](#4-troubleshooting)

How `delegate` runs a local or LAN model through headless `opencode run` for the `local`, `mixed`,
and `a/b local-sonnet` routes. The main agent still plans, reviews, scores, and fixes. The child
process is the implementer.

- Run **at most one** local worker at a time. A single local GPU serializes concurrent requests (or
  splits KV cache and shrinks usable context), so parallel local fan-out hurts both speed and
  quality. Parallelizing one local worker with a cloud implementer (`mixed` or `a/b local-sonnet`)
  is fine because they do not contend for the same hardware.
- Keep local briefs tight and single-unit. Local models usually have smaller context windows than
  frontier cloud models, so list exact paths, exact edits, and exact verification commands.

## 1. Preflight and model

Run the preflight script (resolve the path to `scripts/local-tier.sh` in this repo):

```bash
bash <repo-scripts>/local-tier.sh --preflight
```

Pass an explicit `<provider>/<model>` as a second argument if the user named one in this request.

The script checks four things without hardcoding any host, IP, or model name in the repo:

1. `opencode` is on `PATH`.
2. `AGENT_LOCAL_MODEL` (or the explicit model argument) is set and listed by `opencode models`.
3. The configured agent (`AGENT_LOCAL_AGENT`, default `local-worker`) exists in OpenCode so
   `--auto` enforces git-write denies.
4. If `~/.config/opencode/opencode.json` defines `provider.<provider>.options.baseURL`,
   `<baseURL>/models` responds within 2 seconds.

If preflight fails, stop the local route, print the exact error, and offer the other routes. Never
quietly implement the task yourself in the local worker's place.

Name the model and agent in the plan and in the summary, for example
`ollama/<model> (local-worker)`.

## 2. Locked-down OpenCode agent

Unlike `grok`, `opencode run` has `--auto` (auto-approve anything not explicitly denied) but no CLI
`--deny` flag. Without a dedicated agent, `--auto` would permit git writes and inject every
configured MCP server's tool schemas into the local model's context window.

Define `local-worker` once under `"agents"` in `~/.config/opencode/opencode.json` (machine-local,
never committed to a repo):

```json
"agents": {
  "local-worker": {
    "description": "Headless local implementer with MCP tools, subagents, and git writes disabled.",
    "mode": "primary",
    "hidden": true,
    "steps": 100,
    "permissions": [
      { "action": "*", "resource": "*", "effect": "deny" },
      { "action": "read", "resource": "*", "effect": "allow" },
      { "action": "read", "resource": "*.env", "effect": "deny" },
      { "action": "read", "resource": "*.env.*", "effect": "deny" },
      { "action": "read", "resource": "*.env.example", "effect": "allow" },
      { "action": "edit", "resource": "*", "effect": "allow" },
      { "action": "glob", "resource": "*", "effect": "allow" },
      { "action": "grep", "resource": "*", "effect": "allow" },
      { "action": "list", "resource": "*", "effect": "allow" },
      { "action": "external_directory", "resource": "/tmp/**", "effect": "allow" },
      { "action": "shell", "resource": "*", "effect": "allow" },
      { "action": "shell", "resource": "git commit*", "effect": "deny" },
      { "action": "shell", "resource": "git push*", "effect": "deny" },
      { "action": "shell", "resource": "git add*", "effect": "deny" },
      { "action": "shell", "resource": "git tag*", "effect": "deny" },
      { "action": "shell", "resource": "git reset*", "effect": "deny" },
      { "action": "shell", "resource": "git checkout*", "effect": "deny" },
      { "action": "shell", "resource": "git stash*", "effect": "deny" },
      { "action": "shell", "resource": "rm -rf *", "effect": "deny" }
    ]
  }
}
```

In OpenCode, the last matching permission rule wins: `{ "action": "*", "resource": "*", "effect": "deny" }`
clears inherited MCP and subagent permissions, and the following rules re-allow only file tools and
non-destructive shell commands.

## 3. Run

Run from `<repo-root>` (or from `<wt>` for `a/b`, since `opencode run` operates in its current
working directory). Substitute `<model>` and `<agent>` from preflight:

```bash
opencode run --archived --auto \
  --agent <agent> \
  -m <model> \
  -f <scratchpad>/delegate/<slug>/brief-local.md \
  "Execute the attached implementer brief in this repository." \
  > <scratchpad>/delegate/<slug>/local-run.log 2>&1
```

Then read the log with `tail -60 <scratchpad>/delegate/<slug>/local-run.log`.

- `--archived` keeps automated subagent runs out of the interactive OpenCode session list.
- Give the shell call at least 10 minutes (600000 ms where the host takes a timeout). Local
  inference plus test runs can take several minutes.
- Redirect to a log file rather than piping into `tail` so the full output survives if anything
  fails.
- If the run fails, times out, or produces no diff, report exactly that to the user before doing
  anything else — do not quietly implement it yourself instead.

**Exit 0 means nothing.** Before reading the log's narration, check that files actually changed:

```bash
git -C <repo-root> status --short && git -C <repo-root> diff --stat
```

An empty result is a **failed run**, however confident the log sounds.

## 4. Troubleshooting

Re-run at most once with a tighter, more explicit brief (fewer files, exact edits). If the worktree
is still unchanged, stop and report. Never substitute your own implementation without the user
saying so.

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Preflight fails: endpoint unreachable | Local/LAN inference server is stopped or sleeping | Start the server, or pick a cloud route (`cheap` / `balanced`). |
| Preflight fails: agent `local-worker` not found | Agent block not added to `~/.config/opencode/opencode.json` | Add the block from §2 and verify with `opencode debug agents`. |
| `Permission denied: shell` on a safe command | Command matched a deny rule or needed an external path | Check the command in `local-run.log`; keep work inside the repo root. |
| Empty diff after narration | Brief was too broad or hit the model's context/step limit | Split the unit smaller, cite exact file paths and lines, or escalate to `balanced`. |
| Host blocks the `opencode` CLI call | Shell classifier denial on the host side | Do not wrap or rename the binary; ask the user to run the command directly or allow `opencode` in host settings. |
