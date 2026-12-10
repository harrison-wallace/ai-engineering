---
name: summarise
description: Summarise the last reply (default), this session, or landed work in Simplified Technical English, or draft a commit message, PR body, Jira comment, or manager update. Add `plain` for spoken prose. Report-only. Triggers on "/summarise", "summarise that", "recap your last reply", "what landed", "write a commit message", "draft the PR description", "write this up for Jira", "update for my manager", or "say that in plain English".
argument-hint: "[last|session|work|commit|pr|jira|management] [since <ref> | last <n> | <sha> | <base>] [plain]"
user-invocable: true
---

# summarise

One skill, seven inputs. Report only. Do not continue the task, fix, commit, push, open a PR, or post
anywhere.

| Input | You want | Source | Sections |
|---|---|---|---|
| `last` (default) | My last reply, in a shape you can scan | The previous assistant message only | Bullets in reply order, then **Summary** |
| `session` | Where this chat stands, before `/clear` or a handoff | This conversation so far | **Decided**, **Built**, **Parked**, **Open**, then **Summary** |
| `work` | What actually landed | This chat plus git | **Achieved**, **Fixed**, **Implemented**, then **Executive summary** |
| `commit` | A commit message to paste | The staged diff, or the working tree, plus this chat | Subject + body (see `references/formats.md`) |
| `pr` | A PR body to paste | The branch against its base, plus this chat | Title + Summary/Changes/Testing/Notes (`references/formats.md`) |
| `jira` | A ticket record colleagues can reference later | Same as `work` | Jira-ready Markdown (`references/formats.md`) |
| `management` | A 20-second update for a manager | Same as `work` | Short plain update (`references/formats.md`) |

`plain` works with `last`, `session`, and `work` (`jira` and `management` are already plain). It
swaps the bullets for a short spoken retelling (see `references/formats.md`).

Not for: a deep technical report (`summarise-deep`), playing back an ask before work starts
(`restate-ask`), a re-pitch (`explain-again`), understanding the code (`teach`), or lessons to
encode (`reflect`).

## 1. Read the arguments

- The first word picks the input: `last`, `session`, `work`, `commit`, `pr`, `jira`, or
  `management`. With none, use `last`.
- For `work`, `jira`, and `management`, the words after it pick the scope (§2.3). For `pr`, a word
  after it names the base branch (§2.5).
- `plain` anywhere in the arguments turns on plain mode.

When triggered from plain text: "what did we do" or "what landed" → `work`; "where are we" or
"recap this chat" → `session`; "write a commit message" → `commit`; "draft the PR description" →
`pr`; "write this up for Jira" → `jira`; "update for my manager" → `management`; else `last`.

## 2. Collect

### 2.1 `last`

Use only the assistant message immediately before this request (or the named message). Do not pull
in earlier turns, the working tree, or files. If there is no previous assistant message, say so in
one line and stop. Keep the meaning; drop greetings, tool chatter, and repeated points.

### 2.2 `session`

Use the whole conversation so far, including any compaction summary at the top. Verify built items
against `git status --short` so the report does not claim a missing file.

Sort each item into one bucket:

| Bucket | When | Not |
|---|---|---|
| **Decided** | A choice the user made or agreed to | A suggestion nobody took up |
| **Built** | A file, skill, commit, or artefact made or changed in this session | A plan for one |
| **Parked** | Something the user chose to leave for later, by name | Something simply not reached |
| **Open** | An unanswered question, uncommitted work, or next step waiting on the user | A new idea you add now |

Merge related items. Prefer 3–8 bullets across all buckets.

### 2.3 `work`

Default scope is this sitting: this conversation plus the working tree (`git status --short`,
`git diff HEAD --stat`, `git log -8 --oneline`, then `git diff HEAD`). If the tree is clean, use
`git diff HEAD~1..HEAD` and say so.

| They said | Scope |
|---|---|
| `since main`, `since vX.Y.Z`, or `since <sha>` | That range, git only |
| `last <n>` | Those commits, git only |
| `<sha>` | That commit, git only |
| nothing, or `this sitting` | Conversation plus working tree |

If there is no git repo, use the conversation only and say so. Report only what is in the diff or
this chat; leave out plans, suggestions, test runs, and process chatter.

Sort each item into the most specific bucket:

| Bucket | When | Not |
|---|---|---|
| **Fixed** | Something existed and was wrong; it is now correct | New work preventing a future bug |
| **Implemented** | New capability, code, skill, or docs that did not exist before | A one-line tweak |
| **Achieved** | An outcome that is not a new artefact or fix (decision, investigation, migration, DoD met) | A restatement of Fixed or Implemented |

Merge related file changes into one bullet. Prefer 3–7 bullets across all buckets (at most 8 in one).
If nothing landed, print one line ("Nothing landed this sitting: tree clean, no outcomes in chat.")
and stop.

### 2.4 `commit`

Inspect `git status --short`, `git diff --cached --stat`, `git diff HEAD --stat`, and
`git log -10 --format=%s`. Use the staged diff if anything is staged; otherwise use the working tree
and say nothing is staged. Match the repo's commit style from `git log` and `AGENTS.md` / `CLAUDE.md`.
Split into separate commit messages (naming files for each) when changes are independent concerns.

### 2.5 `pr`

The base is the word after `pr`, or `main` (or the remote's default branch). Read
`git log --oneline <base>..HEAD` and `git diff --stat <base>...HEAD`, plus the diffs that matter.
If `.github/pull_request_template.md` (or `.github/PULL_REQUEST_TEMPLATE/`) exists, use its headings.

### 2.6 `jira` and `management`

Collect as for `work` (§2.3), in chronological order (chat order, or oldest commit first for git-only
scopes). Pull reasons from this chat, or from commit/PR messages for git-only scopes ("Reason not
recorded" when absent). Record status (done, partly done, blocked, or "done locally, not yet merged")
and ticket keys matching `\b[A-Z][A-Z0-9]{1,9}-[0-9]+\b` from branch and log (excluding `UTF-8`,
`SHA-256`, `ISO-8601`, `CVE-…`, `RFC-…`, `TLS-…`).

## 3. Language

Write the report mostly in the style of ASD-STE100 Simplified Technical English (matching section 2
of `docs/AGENTS-TEMPLATE.md`):

- Use active voice, simple tenses, plain words, and consistent names for the same idea.
- Keep sentences short (aim for around 20 words or fewer) with one clear idea per sentence, mixing
  short and medium sentences so the prose flows naturally instead of reading choppy.
- Keep paragraphs to 6 sentences or fewer.
- Check that each sentence reads one way only:
  - Make every "it", "they", and "this" point to one clear noun; repeat the noun when unclear.
  - Keep "only" and "not" next to the word they modify.
  - Write "a, b, or both" instead of ambiguous slashes, and break up long noun strings.
  - Prefer periods over semicolons, and avoid em dashes.
  - Put real file, command, flag, and skill names in code font, and be specific ("a column rename
    fails the build", not "schema changes can cause issues").

## 4. Report

For `commit`, `pr`, `jira`, `management`, or `plain`, read
[`references/formats.md`](references/formats.md) and use its exact template.

`last`, `session`, and `work` use this bullet shape:

```markdown
## <Section>
- One concise sentence stating the outcome (not a file path).
  - One or two sentences adding the detail, path, or "so what" without repeating the parent.
```

- Give every bullet exactly one sub-bullet. Leave out empty sections.
- Close `last` and `session` with `## Summary` (one paragraph, six sentences or fewer, no new facts),
  and `work` with `## Executive summary` (two to four sentences: problem, then solution).
- For `last`, omit section headings, follow the reply's order, and keep 3–7 bullets (at most 8).

## Rules

- Report only. Do not fix, commit, push, open a PR, post to Jira, or edit `BOARD.md`, `NOW.md`,
  `CHANGELOG.md`, or phase docs (`/phase sync` updates the board; `/bump-version` writes the
  changelog).
- Use concrete past tense for `work`. No vague filler ("various improvements") and no hedging.
