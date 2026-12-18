# ai-engineering

```text
           ░██                                         ░██                                          ░██

 ░██████   ░██         ░███████  ░████████   ░████████ ░██░████████   ░███████   ░███████  ░██░████ ░██░████████   ░████████
      ░██  ░██░██████ ░██    ░██ ░██    ░██ ░██    ░██ ░██░██    ░██ ░██    ░██ ░██    ░██ ░███     ░██░██    ░██ ░██    ░██
 ░███████  ░██        ░█████████ ░██    ░██ ░██    ░██ ░██░██    ░██ ░█████████ ░█████████ ░██      ░██░██    ░██ ░██    ░██
░██   ░██  ░██        ░██        ░██    ░██ ░██   ░███ ░██░██    ░██ ░██        ░██        ░██      ░██░██    ░██ ░██   ░███
 ░█████░██ ░██         ░███████  ░██    ░██  ░█████░██ ░██░██    ░██  ░███████   ░███████  ░██      ░██░██    ░██  ░█████░██
                                                   ░██                                                                   ░██
                                             ░███████                                                              ░███████
```

![Version](https://img.shields.io/badge/version-3.7.2-6366f1?style=flat-square)
![Skills](https://img.shields.io/badge/skills-40-22c55e?style=flat-square)
![Claude Code](https://img.shields.io/badge/Claude_Code-assets-d97757?style=flat-square)

A home for reusable AI agent and Claude Code files: skills, subagents, slash commands, and hooks.

## Start here

Find the stage you are in, then the skill. Each skill's `SKILL.md` holds its flags, models, and
files.

```
before work   /restate-ask → /design → /prototype → /phase shape
understand    /explain-how · /explain-why · /teach · /draw-infra · /research → /advise · /explain-again
build         /delegate · /diagnose · /guide-setup
check         /review → /review-deep → /trace-impact
ship          /summarise commit → /update-docs → /bump-version → /reflect
```

## Skills

### Plan & design

| Skill | What it does |
|---|---|
| [restate-ask](skills/restate-ask/SKILL.md) | Play back your ask before work starts: goal, scope, what done looks like, unclear words, and numbered yes or no assumptions. Report-only. From pstack `in-your-own-words`. |
| [advise](skills/advise/SKILL.md) | Turn research or any skill's findings into the top three moves for this project, each tied to a tiered finding, with a plan-impact table, tests for the unknowns, and what not to do. `deep` adds a judge-tier (Opus or Fable) contrarian. It edits the plan only after `apply`. |
| [design](skills/design/SKILL.md) | Shape a new feature, service, or infra change before code: ground it in the real system, sketch two structurally different designs, screen them, and write a proposed ADR for sign-off. From pstack `architect`. |
| [prototype](skills/prototype/SKILL.md) | Answer one design question that talk cannot settle with throwaway code: a clickable logic demo, or UI variants behind `?variant=`. It records the answer in an ADR, then deletes the code. From Matt Pocock's `prototype`. |
| [define-terms](skills/define-terms/SKILL.md) | Settle the project's names in `GLOSSARY.md`, report drift between the glossary and the code, and write short decision ADRs. From Matt Pocock's `domain-modeling`. |
| [check-architecture](skills/check-architecture/SKILL.md) | Find shallow modules in existing code and infra, where the interface is nearly as complex as what it hides, and report at most five proven candidates. From Matt Pocock's `improve-codebase-architecture`. |
| [improve](skills/improve/SKILL.md) | Look at one feature, service, or infra stack from first principles, prove what to fix, simplify, or deepen, and send each finding to its next skill: research, trace-impact, design, prototype, or delegate. |

### Understand

Read-only, apart from `draw-infra`, which writes its spec to `docs/diagrams/`. `explain-how` says what the code or infra does, `explain-why` says why, and `teach`
runs one or both and teaches the result. `research` covers what outside sources say, and
`advise` (under Plan & design) turns its findings into moves.

| Skill | What it does |
|---|---|
| [explain-how](skills/explain-how/SKILL.md) | Explain how code or infra works today as a senior-engineer mental model, with `file:line` citations and ASCII diagrams. From pstack `how`. |
| [explain-why](skills/explain-why/SKILL.md) | Find why code or infra is the way it is from git history, PRs, ADRs, and docs, with a confidence tier and a source on every claim. From pstack `why`. |
| [teach](skills/teach/SKILL.md) | Teach code, infra, or where a project stands in plain English, with diagrams built up one part at a time. Infra is drawn from the repo's real files. "Where are we" gets a tabbed page of roadmap, slices, infra as built and planned, and open decisions. From pstack `teach`. |
| [draw-infra](skills/draw-infra/SKILL.md) | Draw infra or app architecture from the repo's files: a spec you write, laid out by a script, with flows, a dev/prod switch, and a trust-boundary layer. `update` and `check` flag parts that no file defines. Optional AWS icons and draw.io. From vidanov and konraddzbik diagram skills. |
| [research](skills/research/SKILL.md) | Research a question against outside sources and give the answer first, with a confidence tier, a source, and a date on every claim. It waits for your approval of its plan. |
| [explain-again](skills/explain-again/SKILL.md) | Type it when a reply did not land. The agent re-pitches it with the context you were missing, in plain English and the project's glossary terms. From Matt Pocock's `wait-what`. |

### Build & fix

| Skill | What it does |
|---|---|
| [delegate](skills/delegate/SKILL.md) | Implement the work just discussed through the right implementer (self, Sonnet, Opus, Haiku, Local, Grok, or a mix), picked from a menu with relative cost and time. It then reviews and scores the result. |
| [diagnose](skills/diagnose/SKILL.md) | Find and prove the cause of one reported failure: a loop that goes red first, ranked guesses you approve, one probe at a time, then a fix after your yes. From Matt Pocock's `diagnosing-bugs`. |
| [guide-setup](skills/guide-setup/SKILL.md) | Write a bash script that walks you through steps only you can do (dashboards, keys, CI and Jenkins credentials, SSM), for you to run in your own terminal. From Matt Pocock's `wizard`. |
| [fix-prose](skills/fix-prose/SKILL.md) | Cut AI writing tells from the repo's prose and fix them in place, or report them with `scan`. From pstack `unslop`. |
| [fix-comments](skills/fix-comments/SKILL.md) | Delete code comments that repeat the code, tell its history, or excuse a shortcut, and list each shortcut as a hack to fix. Decisions go into ADRs after your approval. From a Matt Pocock prompt. |
| [fix-react-doctor](skills/fix-react-doctor/SKILL.md) | Run `react-doctor` and fix the React anti-patterns it reports until the score reaches 100, checking the build along the way. |
| [fix-input-overflow](skills/fix-input-overflow/SKILL.md) | Check whether native date and time inputs overflow on iOS Safari, and apply the global CSS reset if they do. |

### Review & check

| Skill | What it does |
|---|---|
| [review](skills/review/SKILL.md) | Quick pre-commit check of the working diff for bugs, security, bloat, and maintainability, as a verdict and a severity table. Report-only. |
| [review-deep](skills/review-deep/SKILL.md) | Deep review of one change: what it does, the old decisions it undoes, what it breaks outside the diff, and the repo's own checks, with a proof for each finding. Report-only. |
| [trace-impact](skills/trace-impact/SKILL.md) | Find what a change could break outside its diff, across every repo in `~/git`, for software, infra, or both, and prove the facts that grep cannot. From pstack `blast-radius`. |
| [check-public-ready](skills/check-public-ready/SKILL.md) | Check the diff, the whole repo, or its history for material that is unsafe on a public repo: secrets, PII, keys, internal URLs, and dumps. Report-only. |
| [check-npm-supply-chain](skills/check-npm-supply-chain/SKILL.md) | Check a repo for npm supply-chain compromise: malicious install hooks, credential stealers, exfil workflows, and tampered lockfiles. Report-only. |
| [check-ui-tells](skills/check-ui-tells/SKILL.md) | Scan a web UI's code or live URL for the typical AI-generated design tells, with evidence and a cluster score. Report-only. |
| [check-primitives](skills/check-primitives/SKILL.md) | Check the diff for rules kept in `if`s and flags instead of a data structure: flags that must agree, a branch for each kind, `useState` clusters. Each finding names the primitive. Report-only. From pstack `principle-model-the-domain`. |
| [review-product](skills/review-product/SKILL.md) | Review a product or launch plan against Dax Raad's principles: shareable marketing, one Aha moment, and primitives-first retention, mapped against the real data model. `feature` judges one planned feature. |
| [review-site](skills/review-site/SKILL.md) | Review a website against the premium-website framework: the first impression, cognitive fluency, Peak-End micro-interactions, current trends, and ownership. |

### Ship & record

| Skill | What it does |
|---|---|
| [summarise](skills/summarise/SKILL.md) | Summarise the last reply, the session, or what landed, or draft a commit message, a PR body, a Jira update, or a manager update. Report-only. `plain` mode from pstack `bro`. |
| [summarise-deep](skills/summarise-deep/SKILL.md) | The deep version of `summarise`: a technical report with the mechanism, the reasons, the trade-offs, what was verified, and the risks, with every claim checked against git. |
| [update-docs](skills/update-docs/SKILL.md) | Find statements in the docs that the code has made wrong, prove each one, and fix it in place, or report with `scan`. |
| [bump-version](skills/bump-version/SKILL.md) | Cut a release in any repo: bump every version mirror and write a CHANGELOG entry from the diff. It defers to a repo-local release flow. |
| [showcase](skills/showcase/SKILL.md) | Pitch the work you just did as an X post, article, or video idea: drafts to rewrite, with proof from the session. Grok checks each hook on X when installed, and `deep` reads this project's last 7 days. It never posts. |
| [reflect](skills/reflect/SKILL.md) | Mine this session, or the last few, for durable lessons, and route each to the narrowest home: a skill, `CLAUDE.md`, the AGENTS template, or memory. From pstack `reflect`. |

### Track

| Skill | What it does |
|---|---|
| [phase](skills/phase/SKILL.md) | Long-horizon phase board for the repo you are in: `BOARD.md`, `NOW.md`, and phase docs with checkboxes, open decisions, and DoD. `map` adds a live LAN board with an infra diagram that updates as the plan does. See [docs/phase.md](docs/phase.md). |

### AWS

| Skill | What it does |
|---|---|
| [aws-cost](skills/aws-cost/SKILL.md) | AWS spend for one account, read-only. `mtd` breaks down month-to-date spend with a forecast, and `optimize` ranks savings by estimated monthly amount. |
| [aws-audit](skills/aws-audit/SKILL.md) | Read-only audit of one AWS account, one service at a time. `s3` checks every bucket for security practice and cost savings. |

### Tools

| Skill | What it does |
|---|---|
| [serve-page](skills/serve-page/SKILL.md) | Serve a self-contained HTML page on your LAN, on the first free port from 38081, and stop it when you are done. Other skills build their pages through it, with one shared dark theme and rules for tabs, layers, steppers, and infra diagrams. |
| [list-skills](skills/list-skills/SKILL.md) | List every skill this profile and project can run, with when to use each, or recommend the right one with `for <task>`. |

`imp-grok-4-5`, `imp-grok-4-6`, `imp-grok-4-7`, and `imp-sonnet` (merged into `delegate`), and
`summarise-work` (merged into `summarise work`) are archived under [archive/skills](archive/skills).
They are not installed and do not trigger.

## Install

This repo is the source of truth, and each Claude Code profile links to it. Run from the repo
root:

```bash
scripts/install-skill.sh <name> [<name>...]           # link into every ~/.claude* profile
scripts/install-skill.sh --remove <name> [<name>...]  # remove those links
```

- Each profile (`CLAUDE_CONFIG_DIR`, see [docs/CLAUDE-PROFILES.md](docs/CLAUDE-PROFILES.md)) gets
  its own direct link. A link never chains through another profile.
- The script skips a profile that holds a real folder by that name. `--remove` deletes only links
  that point into this repo.
- Edits here are live at once. A new skill shows up at the next session start.
- Grok and OpenCode also load `~/.claude/skills/`, so the same link serves all three.
- For agents and commands, link the single `.md` file into `~/.claude/agents/` or
  `~/.claude/commands/`.
- For a profile that needs its own variant of a skill, keep a real folder in that profile, or add
  the variant here under another name.

### Antigravity (Gemini)

Antigravity loads this repo directly through `~/.gemini/config/skills.json` plus a short global
compatibility rule in `~/.gemini/config/rules/` (no symlinks needed). See
[docs/ANTIGRAVITY.md](docs/ANTIGRAVITY.md) for the config snippets and host-aware skill notes.

### README and skill checks

`scripts/check-readme.sh` fails when the skills badge does not match the number of `skills/`
folders, when a skill has no table row (or has two), when a row links a missing skill, when a row's
"What it does" cell is over 300 characters, when a `SKILL.md` `name` does not match its folder,
when a `SKILL.md` body exceeds 500 lines, when a `description` exceeds 1,024 characters, when a
skill sets `model:` in frontmatter, when a reference file is nested more than one level deep, or
when a reference file over 100 lines lacks a `## Contents` heading.
The pre-commit hook runs it with `--staged`. Enable the hook once per clone:

```bash
git config core.hooksPath .githooks
```

### Fable tier

Some skills hand one judgement to a subagent in a fresh context: a judge, a synthesizer, a
contrarian, or an inverted design runner. By default that subagent runs on Opus at `high`. If your
account has Fable, turn on the Fable tier and that one role runs on Fable at `medium` instead.
Add this to the `env` block of the profile's `settings.json`:

```json
"env": { "CLAUDE_FABLE_TIER": "1" }
```

- It takes effect at the next session start. To turn it off, remove the line or set it to `0`.
- Only the judge role changes. Haiku reads, Sonnet fan-out, and the main session stay the same,
  so a profile without the flag runs exactly as before.
- If a Fable call fails (rate limit, refusal, no access), the skill re-runs it on Opus `high`.
- Fable costs twice as much per token as Opus, but at `medium` it uses fewer tokens. This
  follows the escalation rule: one model size up, at a lower effort.
- Skills that use it: `advise`, `check-architecture`, `design`, `explain-how`, `explain-why`,
  `improve`, `reflect`, and `research`, each on its `deep` level.
- Each skill runs `scripts/fable-tier.sh` when it loads, to get the model and effort. It finds the
  script through its symlink into this repo, so install skills with `scripts/install-skill.sh`,
  not by copying. The rule for new skills is in [AGENTS.md](AGENTS.md) under **Model routing**.

### Grok tier

Some skills can run the headless `grok` CLI on their own when it is installed: the X researcher on
`research deep`, the X hook check on `showcase` (default and `deep`), and the Grok routes that
`delegate` offers. Grok is **opt-in** (off by default) to save Grok usage. Turn it on in your shell
environment or a profile's `settings.json`:

```json
"env": { "CLAUDE_GROK_TIER": "1" }
```

- When unset or set to anything other than `1`, each skill takes its no-Grok path: `research deep`
  runs without the X angle, but keeps the judge-tier synthesizer and the claim checker. `showcase`
  skips the X check. `delegate` leaves the Grok routes out of its menu, and `a/b` defaults to
  `sonnet-opus`. Every run reports Grok as `off`.
- A Grok route that you name, such as `/delegate grok`, still runs.
- Each skill runs `scripts/grok-tier.sh` when it loads, the same way as `fable-tier.sh`.

### Local tier

`delegate` can route single-unit work (or an `a/b local-sonnet` comparison) to a local or LAN model
through headless `opencode run`. Like Fable and Grok, the local tier is **opt-in** (off by default)
and uses harness-neutral env vars so you can export them once in `~/.bashrc` / `~/.zshrc` for every
harness (or override them in a profile's `settings.json`):

```bash
export AGENT_LOCAL_TIER=1
export AGENT_LOCAL_MODEL="<provider>/<model>"
```

- Configure the provider endpoint (for example Ollama or LM Studio) and a locked-down
  `local-worker` agent in your machine-local `~/.config/opencode/opencode.json` — see
  [skills/delegate/references/local.md](skills/delegate/references/local.md) for the agent snippet
  and preflight check. No hostnames, IPs, or model tags are hardcoded in this repo.
- Optional: set `AGENT_LOCAL_AGENT` to override the default `local-worker` agent name.
- When unset or not `1`, `delegate` omits `local` and `local-sonnet` from its menu and reports
  Local as `off`. An explicitly named `/delegate local` still runs if preflight passes.
- Each skill runs `scripts/local-tier.sh` at load time, and `scripts/local-tier.sh --preflight`
  before a run to check OpenCode, the model, the locked-down agent, and endpoint reachability.

## Adding a skill

Follow the checklist in [AGENTS.md](AGENTS.md): name it by a verb from the Naming table, add one
table row here, run `scripts/check-readme.sh`, link it with `scripts/install-skill.sh`, and credit
a port in its row and in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

```
skills/
  my-skill/
    SKILL.md        # required: frontmatter + instructions
    references/     # optional supporting files
```

```markdown
---
name: my-skill
description: One line saying what this does and when to use it.
---

Instructions for the skill go here.
```

## Layout

```
skills/      Agent Skills: one folder per skill, each with a SKILL.md
agents/      Subagent definitions: one .md file per agent
commands/    Custom slash commands: one .md file per command
hooks/       Executable hook scripts (e.g. block-git-writes.sh) referenced from settings.json
docs/        Supporting documentation (templates, cheat sheets)
scripts/     Repo maintenance: install-skill.sh, check-readme.sh, fable-tier.sh, grok-tier.sh, local-tier.sh
.githooks/   Git hooks (pre-commit runs check-readme.sh)
AGENTS.md    Canonical instructions for AI agents working in this repo (shared across harnesses)
CLAUDE.md    One-line `@AGENTS.md` pointer for Claude Code
THIRD_PARTY_NOTICES.md  Licenses for adapted upstream work (pstack and Matt Pocock's skills, MIT)
```

These folders mirror Claude Code's own layout: `~/.claude/skills/<name>/`,
`~/.claude/agents/<name>.md`, and `~/.claude/commands/<name>.md`, or the same under a project's
`.claude/`. Agent files take `name`, `description`, and optional `tools` and `model` frontmatter.
Hooks are wired up through `settings.json` and must stay executable.

`docs/adr/` and the `phase` trees (`docs/plans/`, `docs/phases/`) are local and gitignored.

## Design principles (from research)

The template, hooks, and skills in this repo follow six findings from 2026 agent-harness and
`AGENTS.md` research (Anthropic *Unhobbling agent harnesses*, Microsoft Research *Freehand*, ETH
Zurich *Evaluating AGENTS.md*, and Claude Code / Fable 5.2 docs):

- **Keep `AGENTS.md` short and non-discoverable.** Stay under 200 lines and record only what an
  agent cannot read from the code (exact build/test commands, gotchas, ports, hard boundaries).
  Generic coding platitudes and repo overviews raise token cost by 20%+ without improving pass
  rates.
- **One shared file, one pointer.** Put repo instructions in `AGENTS.md` (read across Claude Code,
  Antigravity, Grok Build, OpenCode, and GitHub Copilot CLI) with a 1-line `CLAUDE.md` containing
  `@AGENTS.md`. Keep harness-specific routing in user-level config (`~/.claude/CLAUDE.md`).
- **Enforce zero-exception rules in code, not prose.** Move strict checks into hooks, permission
  `deny` rules, linters, and pre-commit scripts (`hooks/block-git-writes.sh`,
  `scripts/check-readme.sh`). Keep a short prose boundary in `AGENTS.md` only as defense-in-depth
  for harnesses that do not run hooks.
- **Unhobble frontier models, keep structure for smaller ones.** Frontier models (Opus 5.5, Fable
  5.2, Gemini 4) self-verify natively; redundant double-check prompts, ALL-CAPS boosters, rigid
  word-count rules, and mandatory subagent fan-out add 11%–89% cost for no gain. Smaller or
  lower-effort models (Haiku, Sonnet `low`, smaller open models) still benefit from explicit briefs
  and checklists.
- **Guard the skill startup budget.** Keep skill `description` text concise (~220–400 chars, hard
  cap 1,024) and set `disable-model-invocation: true` on manual side-effect workflows so they never
  auto-trigger or overflow startup metadata budgets.
- **Prune on every model upgrade.** Rules and cautions pile up over time. Run `/doctor prompt-audit`
  and `/skill-doctor` in Claude Code (and `/reflect`'s prune pass) to delete stale instructions
  instead of layering new ones on top.

## Docs

- [docs/phase.md](docs/phase.md): the `phase` commands, a phase from start to finish, and the rules
  of the board.
- [docs/AGENTS-TEMPLATE.md](docs/AGENTS-TEMPLATE.md): the harness-agnostic starting point for a new
  repo's `AGENTS.md` (paired with a 1-line `CLAUDE.md` containing `@AGENTS.md`). Copy it in, fill
  the `REPO:` blocks, and delete what does not apply. Sections 1, 2, 5, and 6 are standardized
  across repos; sections 3 and 4 hold per-repo commands and boundaries.
- [docs/opencode-console-models.md](docs/opencode-console-models.md): a dated chart of the models
  on OpenCode Console, with price, context, benchmarks, and best use. Check its **Updated** date,
  because the catalogue and prices move.
- [docs/CLAUDE-PROFILES.md](docs/CLAUDE-PROFILES.md): how to set up several Claude Code profiles,
  user-level subagent routing, and deterministic hook/permission guardrails.
- [docs/ANTIGRAVITY.md](docs/ANTIGRAVITY.md): how to load and run these skills in Google Antigravity (Gemini).

## Versioning

The repo is versioned as a whole: `package.json` holds the current version, `CHANGELOG.md` records
what changed, and each release is tagged (`git tag vX.Y.Z`). **Patch** is a tweak to an existing
asset, **minor** adds a skill, agent, or command, and **major** renames or removes an asset, or
changes how it is invoked. Run `/bump-version` to cut a release.
