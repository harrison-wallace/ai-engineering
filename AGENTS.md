# ai-engineering

This repo houses reusable AI coding agent assets (Agent Skills, subagent definitions, slash
commands, and hooks) shared across Claude Code, Antigravity, Grok Build, OpenCode, and GitHub
Copilot CLI. It contains no application code.

- `skills/<name>/SKILL.md` — Agent Skills. Frontmatter needs `name` (kebab-case, matching the
  folder) and `description` (what it does and when to trigger).
- `agents/<name>.md` — subagent definitions with `name` and `description` frontmatter.
- `commands/<name>.md` — custom slash commands.
- `hooks/` — executable hook scripts (see `docs/CLAUDE-PROFILES.md` for wiring).

Naming: a skill is named `<verb>-<object>`, or a bare verb, after the action it does. Each verb has
one meaning, and its synonyms are never used:

| Verb | Means | Not |
|---|---|---|
| `review` | Judge a change or a plan against criteria | assess, critique |
| `check` | Scan for a known class of problem and report it, then offer next steps | audit, scan, verify |
| `trace` | Follow what a change touches outside its diff | |
| `explain` | Say how or why something is the way it is | describe |
| `diagnose` | Find and prove the cause of a reported failure | debug, troubleshoot |
| `design` | Shape something new, and write the ADR | architect |
| `prototype` | Build throwaway code that answers one design question | mock, spike |
| `guide` | Walk a human through steps only they can do | walkthrough, howto |
| `define` | Settle the names of things | |
| `draw` | Turn a system into a diagram from its real files | sketch, visualise, chart |
| `research` | Find what outside sources say | |
| `advise` | Turn findings into ranked moves for this project, and change the plan on approval | recommend, suggest, consult |
| `summarise` | Restate work or a chat | recap |
| `restate` | Play back an ask before work starts | |
| `reflect` | Find lessons to encode or prune | |
| `fix` | Change code to remove a known problem | repair, clean |
| `improve` | Find what to fix, simplify, or deepen in one existing area, and drive the chosen change | refactor, optimise, enhance |
| `update` | Bring something into line with its source | sync, refresh |
| `serve` | Make a page open on the LAN | host, publish |
| `showcase` | Pitch work just done as a post, article, or video idea | promote, market |
| `list`, `bump`, `delegate`, `teach` | As the word says | |

A domain group may lead with its noun (`aws-cost`, `aws-audit`), and `phase` stays a noun with
modes. `-deep` marks the deep partner of a skill, with the same core inputs (`review` and
`review-deep`, `summarise` and `summarise-deep`). An input that only makes sense short, such as
`summarise management`, can stay on the quick side. Elsewhere, depth is a `lite` or `deep`
argument. A new verb needs a row in this table first.

When adding or removing a skill, update the skills-count badge and the Skills table in `README.md`
(each row is a hook of one or two sentences, 300 characters at most, ending with any port credit),
then run `scripts/check-readme.sh`. Install it into every profile with
`scripts/install-skill.sh <name>`, or remove the links with `scripts/install-skill.sh --remove <name>`.

## Skill structure

`scripts/check-readme.sh` (and `.githooks/pre-commit`) deterministically checks these structural
rules: `SKILL.md` body under 500 lines, `description` under 1,024 characters (aim for 220–400 chars
to save startup listing budget across all harnesses), no `model:` field in skill frontmatter,
references at most one level deep, and `## Contents` on any reference file over 100 lines.

Additional conventions:
- Keep frontmatter portable across Claude Code, Antigravity, Grok Build, OpenCode, and Copilot CLI:
  stick to `name`, `description` (including triggers), `argument-hint`, `disable-model-invocation`,
  `user-invocable`, and `allowed-tools`. Avoid harness-specific keys like `when_to_use`, `paths:`,
  or `context: fork` in shared skills.
- Set `disable-model-invocation: true` on side-effect or heavy workflows that should only run via
  explicit `/command`.
- Put repeatable mechanical steps in a script under the skill's folder so only script output enters
  context.
- Write each subagent prompt so that it stands alone: a fresh subagent does not see this chat,
  loaded skills, or files already read.
- When upgrading to a new frontier model generation, run `/doctor prompt-audit` and `/skill-doctor`
  in Claude Code to prune stale rules and unused skills.

## Model routing (Claude Code skills)

Every Agent call in a skill, and every `agents/<name>.md` definition, follows the routing table in
`docs/CLAUDE-PROFILES.md` (with Antigravity translations in `docs/ANTIGRAVITY.md`):

- Name the `model` on every call. Set `effort` on every call except a Haiku read (which uses its
  default). Name `model: haiku` explicitly on `Explore` calls, or Explore runs on the main model.
- Prefer Fable `medium` over Opus `xhigh` or `max` unless an eval shows Opus higher effort wins.
- Keep code edits and judgement calls that need the chat on the main session. Send parallel
  reading, search, and independent fresh-context review to subagents; never let two subagents write
  the same files.
- Escalate in order: raise effort one level, then step up one model size at a lower effort,
  re-running only failed units. Reserve explicit self-check prompts for Haiku or Sonnet `low`
  workers (Opus 5.5 and Fable 5.2 self-check natively).
- For judge roles that would run on Opus `high`, use
  `` !`bash "${CLAUDE_SKILL_DIR}/../../scripts/fable-tier.sh"` `` and add
  `allowed-tools: Bash(bash *scripts/fable-tier.sh)` to frontmatter. Name the tier, not Opus, in
  the skill's level table and report.
- For skills that run `grok` without the user naming Grok, use
  `` !`bash "${CLAUDE_SKILL_DIR}/../../scripts/grok-tier.sh"` `` and add
  `Bash(bash *scripts/grok-tier.sh)` to `allowed-tools`.
- For skills that offer a local OpenCode model (`AGENT_LOCAL_TIER=1`), use
  `` !`bash "${CLAUDE_SKILL_DIR}/../../scripts/local-tier.sh"` `` and add
  `Bash(bash *scripts/local-tier.sh*)` to `allowed-tools`. Never hardcode LAN IPs, hosts, or
  personal model names in the repo.
- Do not set `model` in a skill's frontmatter (it invalidates the prompt cache), and do not rely on
  `CLAUDE_CODE_SUBAGENT_MODEL` (per-call `model` wins and it does not affect Explore).
- Add a fan-out stage, or move a role to a cheaper model, only when a test on saved inputs shows
  that it keeps the result compared to one main-session run.

## Porting an upstream skill

For a skill from pstack (`~/git/plugins/pstack`, a clone of `cursor/plugins`) or another plugin:

1. Summarize what it does, then check how it fits the user's sessions and setup.
2. Give your thoughts and numbered questions. Build nothing until the user answers.
3. Name the port by its verb from the Naming table, unless the user picks a name. Credit the source
   in its README row, and add it to `THIRD_PARTY_NOTICES.md` with the upstream license.
4. Never edit the upstream clone or `plugins/cache`.

## Versioning

Versioning is repo-level: `package.json` version + `CHANGELOG.md` + git tags. Use the
`bump-version` skill to cut a release (there is no `tsconfig.json` here, so the TypeScript
pre-flight does not apply).
