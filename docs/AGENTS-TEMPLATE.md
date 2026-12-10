# AGENTS.md

<!--
AGENTS-TEMPLATE.md — AI agent instructions for a repository (works across
Claude Code, Antigravity, Grok Build, OpenCode, and GitHub Copilot CLI).

1. Copy this file to the repository root as AGENTS.md.
2. Add a 1-line CLAUDE.md next to it containing only: @AGENTS.md
   (Claude Code expands @AGENTS.md on every version, never double-reads it,
   fires InstructionsLoaded hooks, and still reads it alongside CLAUDE.local.md.)
3. Fill every "REPO:" block below, then delete these comments.

Sections 1, 2, 5, and 6 are standardized across repos. Edit them here, not
per-project. Sections 3 and 4 hold real repo commands and boundaries.
Keep machine-specific values (absolute paths, hostnames, usernames) in the
copy, not here. Put project-specific sections (domain rules, gotchas) between
4 and 5. Keep the final file under 200 lines.
-->

These rules apply to AI coding agents working in this repository. Keep work
focused, leave deployment and version control to the owner, and keep the file
short.

---

## 1. Core Rules

- **Ask when blocked or ambiguous.** State assumptions briefly. When an
  ambiguity changes the design or scope, ask a short numbered list of questions
  answerable in a few words before editing.
- **Surgical changes.** Change only what the request covers. Do not add
  unrequested features, tests, docs, or refactors; mention them at the end if
  worth doing.
- **Phase board.** When `docs/plans/NOW.md` exists, read it first, then only
  the phase doc it names. `docs/plans/BOARD.md` owns phase status (at most one
  `in progress`). Use `/phase sync`, `/phase advance slice`, and `/phase
  advance phase` to update it.

<!--
REPO: backward compatibility. Keep one of the two lines below. Delete the other.
- **Do not preserve backward compatibility** unless the owner asks for it. This
  is an internal tool; prefer a clean design over an old interface.
- **Preserve backward compatibility.** External clients depend on this
  interface. A breaking change needs owner approval and a MAJOR version bump.
-->

---

## 2. Language Style

Write replies and documentation mostly in the style of ASD-STE100 Simplified
Technical English: short sentences, one idea per sentence, active voice,
consistent words for the same idea, and plain language without unnecessary
jargon. Make pronouns unambiguous, use real names for files, commands, flags,
and skills in code font, and stay concise without losing key context.

---

## 3. Commands and Scope

<!--
REPO: replace these placeholders with real paths and commands. Only include
commands and conventions an agent cannot infer quickly from the repo.
-->

- **Source:** `<SOURCE_DIRS>`
- **Tests:** `<TEST_COMMAND>` (single test: `<SINGLE_TEST_COMMAND>`)
- **Lint / typecheck:** `<LINT_COMMAND>`
- **IaC validate:** `<IAC_LINT_COMMAND>` (in `<IAC_DIR>`)
- **Read-only CLI tools:** `<READ_ONLY_CLI_TOOLS>` (ask the owner to log in
  when a protected profile or account is needed)
- **Docs to keep in sync:** `README.md` and `<OTHER_DOCS>` when a code change
  makes them wrong.

---

## 4. Boundaries

<!--
REPO: replace placeholders with real names. Where your harness supports
deterministic enforcement (Claude Code / Grok Build hooks and permissions.deny,
or OpenCode opencode.json permissions), enforce these rules there as well so
they do not rely on prose alone.
-->

- **Version control:** The owner runs all git writes manually. Ask before
  running `git add`, `git commit`, `git push`, `git rebase`, `git reset`, or
  similar write operations.
- **Deployment and production:** The owner controls all deploys and production
  writes (`<DEPLOY_SCRIPT>`, `<PRODUCTION_TARGET>`, infrastructure stacks,
  published releases). Ask for explicit approval first, and keep confirmation
  flags intact.
- **Secrets:** Do not read, print, or copy values from secret stores, parameter
  stores, or credential files, and never write credentials, account numbers, or
  customer data into the repository.
- **Destructive actions:** Ask before deleting, terminating, or modifying any
  deployed resource in any environment.
- **Markdown files:** Create or edit `.md` files only when requested, when a
  code change makes a `README.md` wrong, or during the release flow below.
- **Background processes:** Stop any local server or process you start as soon
  as testing finishes (see section 6).

---

## 5. Version and Changelog Flow

<!--
REPO: name the version files and release tool. Delete this section if the
repository is unversioned.
-->

`<VERSION_FILES>` hold the version; `CHANGELOG.md` holds the full format rules.
Use `<RELEASE_TOOL>` when the owner asks for a release. Do not bump a version
unasked.

| Increment | When to use | Example |
| --- | --- | --- |
| **PATCH** (x.y.+1) | Bug fix, security fix, performance, docs, or pipeline change. | `<PATCH_EXAMPLE>` |
| **MINOR** (x.+1.0) | New feature or non-breaking enhancement. | `<MINOR_EXAMPLE>` |
| **MAJOR** (+1.0.0) | Breaking change affecting an existing client. | `<MAJOR_EXAMPLE>` |

Start each changelog entry with `ADDED`, `CHANGED`, `FIXED`, `SECURITY`,
`PERFORMANCE`, `DOCUMENTATION`, or `PIPELINE`, and include the ticket key
(for example `<TICKET_EXAMPLE>`).

<!-- Project-specific sections (domain rules, gotchas, architecture notes an
     agent cannot read from the code) go here, before section 6. -->

---

## 6. Verification and Local Test Port

- **Check scope:** During a task, run only the checks that cover what changed.
  Run the full suite once at the end when shared code, a root config, or a
  lockfile changed. Report which checks ran, and state what you did not verify
  and why.
- **Reserved port `38080`:** Bind any local dev or preview server to port
  `38080` (for example `next dev -p 38080`, `vite --port 38080`,
  `PORT=38080 npm start`) so it never collides with a running app on default
  ports (`3000`, `5173`, `8080`).
- **PID-only shutdown:** Track the exact PID you started and `kill` only that
  PID when done. Avoid broad pattern kills (`pkill -f node`, `pkill -f next`).
  If `38080` is occupied, inspect `ss -ltnp | grep 38080` and confirm ownership
  before killing it.
