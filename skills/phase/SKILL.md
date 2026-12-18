---
name: phase
description: Long-horizon phase board for the cwd repo (BOARD.md, NOW.md, phase docs, optional live LAN board via map.json). Modes: status (default), init, sync, shape, advance slice|phase, map, prune, help. Triggers on "/phase", "where are we on the plan", or "BOARD.md" / "NOW.md".
user-invocable: true
argument-hint: "[status|init|sync|shape|advance [slice|phase]|map|prune|help]"
---

# phase

A repo-local board that survives a new chat or a tool switch. Chat memory and in-session todos do
not. Templates: [NOW.template.md](NOW.template.md), [BOARD.template.md](BOARD.template.md),
[PHASE.template.md](PHASE.template.md).

This skill is user-scoped and operates on the cwd repo (never copied into it). Keep the board as the
tracker, `NOW.md` as a short pointer, and checkboxes/DoD inside phase docs. Avoid `/session` or
`/status` command names (Grok built-ins) and keep tracking in these markdown files rather than
creating external issue trackers.

## Modes and edit boundaries

Each mode touches **only** the files in its "Writes" column and stops without starting product work
unless the user explicitly asked to continue.

| Mode | Job | Writes |
|---|---|---|
| `status` (default) | Read-only brief from NOW + active phase + git | Nothing |
| `init` | Create `NOW.md`, `BOARD.md`, dirs, gitignore; migrate `SESSION.md`/`STATUS.md` | See `references/init-and-prune.md` |
| `sync` | Refresh `NOW.md`, active checkboxes, open decisions, and `map.json` | `NOW.md`, active phase doc, `BOARD.md` (`Updated`/`Note`), `map.json` |
| `shape` | Create or sharpen a phase doc; mark board row `shaped` | Target phase doc, `BOARD.md` row, `map.json` |
| `advance slice` | Close current slice (bare `advance` means this); keeps phase `in progress` | Active phase doc, `NOW.md`, optional board log, `map.json` |
| `advance phase` | Close phase when DoD is met; pull next `shaped` row in | Active phase doc, `BOARD.md`, `NOW.md`, `map.json` |
| `map` | Write/refresh `docs/plans/map.json` and render the live board | `docs/plans/map.json` |
| `prune` | Propose archiving done/superseded docs (file-by-file confirmation) | See `references/init-and-prune.md` |
| `help` | Print the Modes table + "the board is the tracker; NOW is not the plan." | Nothing |

Parse the first mode word after `/phase` or `phase` (bare `/phase` → `status`). Legacy aliases:
`session-init` → `init`; `session-check`/`session-start` → `status`; `session-snap`/`session-end` →
`sync`; `session-prune` → `prune`; `session-help` → `help` (mention the new name once).

When suggesting the next command, always write the full form (`/phase advance slice` when slice
items are all ticked, `/phase advance phase` when the phase DoD looks met) rather than bare
`/phase advance`.

## File ownership

| File | Owns |
|---|---|
| `docs/plans/NOW.md` | Current phase id + path, active slice, one-line blocked, `Updated`, optional `Parallel:` line |
| `docs/plans/BOARD.md` | Ordered phase rows (at most one `in progress`; next is first `shaped` after it), status, doc link, close log |
| `docs/phases/<id>.md` | Goal, appetite (DoD, slice count, no-gos — no days/weeks/sprints), checkboxes, DoD, deferred |
| `docs/plans/map.json` | Optional infra parts, edges, and links to slices/decisions (not the plan itself) |
| `docs/plans/mvp/*.md` | Phase docs if the repo already keeps them there |

- If `NOW.md` and `BOARD.md` disagree, `BOARD.md` wins (the unique `in progress` row); rewrite `NOW.md`.
- Locked choices live in `DECISIONS.md` or ADRs; unshaped ideas are `Later` on `BOARD.md` or a
  committed root `ROADMAP.md`; git and the close log are history. Keep landed lists, Parking, and
  dirty-file lists out of `NOW.md`.
- A side track running beside the current phase goes on `NOW.md`'s optional
  `Parallel: <id> — <one line>` line while its board row stays `shaped`.
- Skip `archive/` on reads, and create `archive/` only when `prune` applies an archive.

## Init and Prune

Read [`references/init-and-prune.md`](references/init-and-prune.md) and follow it.

## Status

Read-only.

1. If `BOARD.md` is missing, tell the user to run `/phase init` and stop.
2. Run `python3 -I <skill-dir>/scripts/progress.py <repo>`. Then read `NOW.md`, `BOARD.md`, and
   only the active phase doc lines it points to (not `archive/` or every phase doc).
3. Write the report in the shape of [`references/report.md`](references/report.md) §Status. Mention
   dirty files in the reply only.
4. Flag **stale → run `/phase sync`** if commits exist after `NOW.md`'s `Updated` date or
   checkboxes disagree with git. If two rows are `in progress`, report the conflict without picking.
5. Before the final next-step line, print the live board URL if `scripts/board-server.py list` shows
   this repo running, else *"Reply `page` for the board on your LAN."* On `page`, run
   `scripts/render-board.py <repo> <scratchpad>/phase/<repo>` and serve it via
   `../serve-page/SKILL.md` §3 (resolved with `readlink -f`). For a persistent live board, point to
   [`references/map.md`](references/map.md) §4.

## Sync

1. If `BOARD.md` is missing, tell the user to run `/phase init` and stop.
2. Set `NOW.md` and `BOARD.md` `Updated` to today. Rewrite `NOW.md` concisely per
   [`references/report.md`](references/report.md) §NOW.md stays short (moving extra prose out).
3. Tick only checkboxes proven landed in git or this chat. Point `NOW.md` `Slice` at the first
   remaining unchecked slice (or `none`), and refresh `Blocked` and the board row's `Note`.
   Reconcile `## Open decisions`: add new open decisions from this chat, and remove decisions
   settled by a later board log entry, phase doc `## Decisions`, ADR, or `DECISIONS.md` (note where
   recorded; if a later decision contradicts an unticked item or DoD, report the conflict and
   suggest `/phase shape`).
4. Refresh the map ([`references/map.md`](references/map.md) §3).
5. Run `scripts/progress.py <repo>` and report per [`references/report.md`](references/report.md)
   §Sync (one line if nothing changed).

## Shape

1. If id or name is missing, ask. Default path is `docs/phases/<slug>.md` (or `docs/plans/mvp/` if
   the repo keeps phase docs there).
2. If the file exists, sharpen it in place without overwriting a filled DoD. If new, scaffold from
   [PHASE.template.md](PHASE.template.md) with Goal, Appetite, In/Out of scope, and Open decisions
   from what the user already stated (leave empty slices rather than inventing a full breakdown;
   adjust the `Board:` relative link if outside `docs/phases/`).
3. Add or flip the board row to `shaped` (set `in progress` only if nothing is in progress **and**
   the user asked to start it).
4. Refresh the map ([`references/map.md`](references/map.md) §3).

## Advance

Close work whose DoD is met; never mark unfinished work done. Bare `advance` is always
`advance slice`.

1. If `BOARD.md` is missing, tell the user to run `/phase init` and stop.
2. **`advance slice`**: if every item of the current slice is ticked (or the user confirms the rest
   are done), tick the slice, point `NOW.md` at the next unchecked slice (or `none`), optionally
   append one log line, and keep board status `in progress`. Otherwise list what remains without
   writing. When no unchecked slice remains, suggest `/phase advance phase`.
3. **`advance phase`**: if the phase DoD is met (deferred items do not block), mark the board row
   `done`, flip any `**Status:**` line on the phase doc, append one close-log line (`YYYY-MM-DD`,
   phase id, version if any), pull the next `shaped` row to `in progress` (or `none`), and rewrite
   `NOW.md` to its first unchecked slice (or `Phase: none`). Otherwise list unmet DoD lines without
   writing.
4. After any write in step 2 or 3, refresh the map ([`references/map.md`](references/map.md) §3),
   run `scripts/progress.py <repo>`, and report per [`references/report.md`](references/report.md)
   §Advance (also use §Advance for blocked output in steps 2–3), then stop.

## Map

Follow [`references/map.md`](references/map.md) §1 to write or refresh `docs/plans/map.json` and
render the board. When a doc and the code disagree, draw the code and note the discrepancy. Reply
with the parts count, links count, board URL (or setup line from §4), and any unplaced parts.

## Help

Print the Modes table and the line "the board is the tracker; NOW is not the plan." Stop with no
edits.
