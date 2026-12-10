# `phase` rare modes: `init` and `prune`

Read this reference only when running `/phase init` or `/phase prune`.

## Gitignore (`init`)

`init` appends these two lines to `.gitignore` if they are not already present (match with or
without a trailing slash):

```text
docs/plans/
docs/phases/
```

Leave the rest of `.gitignore` intact. If either path is already tracked, warn that `.gitignore`
will not hide it until the owner runs `git rm -r --cached` (do not run that command).

## `init`

1. If `docs/plans/BOARD.md` already exists, say so without overwriting `BOARD.md` or `NOW.md`.
   Still migrate any leftover `SESSION.md` / `STATUS.md` below, ensure the gitignore lines exist,
   and point the user to `/phase status`. Stop.
2. Migrate and delete any leftover pointer file (keep only `NOW.md`):
   - `docs/plans/SESSION.md` or `docs/plans/STATUS.md`
   - repo-root `SESSION.md` or `STATUS.md`
   Create `NOW.md` from `NOW.template.md` if missing. Copy Milestone → `Phase`, Now → `Slice`,
   Blocked → `Blocked`. Add one `in progress` board row only if `BOARD.md` has none and a phase is
   identifiable. Omit Last session, Parking, and Next.
3. Create `docs/plans/` and `docs/phases/` as needed. Write `NOW.md` and `BOARD.md` from their
   templates if missing, setting `Updated` to today. Leave the table empty rather than inventing
   rows (aside from a migrated `in progress` row).
4. Append the two gitignore lines above.
5. If a master plan exists (`IMPLEMENTATION-PLAN.md`, `PROGRESS.md`, `PLAN.md` at repo root or
   under `docs/`), name its path without copying it into `BOARD.md`. Stop without starting product
   work.

## `prune`

Tidy `docs/plans/` and `docs/phases/` so status stays cheap. Edit `NOW.md` or `BOARD.md` only to
update a `Doc` path or `in progress` row whose file was archived.

1. List `docs/plans/` and `docs/phases/` (plus `docs/plans/mvp/` if present).
2. Flag files that are duplicate, superseded, orphaned (not on the board), oversized, leftover
   sitting files (`SESSION.md`, `archive/sittings.md`), or `ROADMAP.md` placed under `docs/plans/`
   (Later belongs on the board or at repo-root `ROADMAP.md`).
3. Propose moving flagged files into `docs/plans/archive/` or `docs/phases/archive/` with a
   one-line pointer on the board or in `docs/phases/README.md` if that index exists. Archive only;
   leave phase docs unmerged, DoDs unchanged, checkboxes untouched, and files outside these trees
   untouched.
4. **Wait.** Apply only what the user confirms, file by file.
