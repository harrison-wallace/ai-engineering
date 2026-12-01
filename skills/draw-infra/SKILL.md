---
name: draw-infra
description: Draw infra or software architecture from the repo's real files, on a LAN page. You write a JSON spec (parts, lanes, boundaries, edges, states, flows, modes) and a script does the layout, routing, and SVG. The page has layer toggles, a trust-boundary layer (public paths, IAM roles, data stores), a dev/prod mode switch, a build-up stepper, one tab per flow with a moving packet, and a parts table. Writes the spec and a Markdown file to docs/diagrams/, and with `drawio` an editable draw.io file. `update` and `check` compare the spec with the files and flag parts that no file defines. Covers Docker hosts, AWS (optional official icons), Kubernetes, and app services. Other skills call its script instead of hand-drawing SVG. Never commits. Triggers on "/draw-infra", "/draw-infra <subject>", "/draw-infra update <name>", "/draw-infra check", "draw the architecture", "diagram our infra", or "show the request flow".
argument-hint: "[<what to draw> | update <spec name> | check [<spec name>]] [plain] [drawio] [icons] [from <doc>]"
---

# draw-infra

Draw what exists. **You write the spec. The script draws.** Never write an SVG coordinate by hand,
and never draw a guess as built.

Adapted from Alexey Vidanov's `aws-architecture-diagram` (layout checks, the companion file, the
render-and-look loop, the audience mode, the draw.io output with its AWS icons, the page icons) and Konrad Dzbik's
`architecture-diagram` (click-through flows, the packet, the mode switch, the grounding rules).
Both are MIT.

## 1. Read the ask

| Ask | Subject |
|---|---|
| No subject | The repo's whole infra |
| A service, a subsystem, a stack, or a folder | That part, and what it talks to |
| A flow: "how login works", "what happens on upload" | The parts the flow touches, plus the flow |
| `from <doc>` | A design doc, an ADR, or a README. Its parts are `planned` unless the code has them |
| `update <name>` | Bring the spec in `docs/diagrams/` into line with the files ([section 7](#7-update-and-check-a-spec)) |
| `check [<name>]` | Report drift and trust findings for one spec, or all of them. Writes nothing ([section 7](#7-update-and-check-a-spec)) |
| The name of a spec in `docs/diagrams/`, with no mode | Same as `update <name>` |

- `plain` → the audience is everyone ([spec.md](references/spec.md#audience)).
- `drawio`, or "for slides", "editable", "draw.io" → also write `docs/diagrams/<slug>.drawio`
  ([spec.md](references/spec.md#drawio)). Give AWS parts an `icon` and AWS boundaries a `kind`.
- `icons` → show the official AWS icons in the page's boxes. Give AWS parts an `icon`, and run
  `python3 -I <skill-dir>/scripts/aws-icons.py fetch` once. Say it downloads the package from
  aws.amazon.com to `~/.cache/draw-infra/`, outside the repo, and that the AWS icon terms apply
  before the page leaves the team. Skip `fetch` when the cache is there.
- A security ask ("trust boundaries", "what is public", "who can reach the data") → add
  [trust marks](references/spec.md#trust-boundaries).
- Add [modes](references/spec.md#modes) when the ask compares shapes ("dev vs prod", "before
  and after the move"), or when the repo runs one system two ways (two compose files, a
  `docker-compose.override.yml`, per-env Terraform). Otherwise, no modes.
- Add flows when the subject is a flow, or when the user names scenarios. Otherwise, offer the
  two or three main flows in the report.
- The slug is the subject in kebab case, such as `checkout` or `infra`.

## 2. Ground it

Read [`references/spec.md`](references/spec.md) first.

- **Infra**: run `python3 -I <skill-dir>/scripts/infra-inventory.py <repo-root>`. Every built
  part comes from this list, or is `unconfirmed`. Run it again with `--refs`, and put each part's
  ref in its `ref` field, so a later `update` can match it ([refs](references/spec.md#refs-and-drift)).
- **Live AWS**: only when the user asks. Ask first, ask again for production, never read
  credential files, make read-only calls only. Use what comes back only to confirm or mark parts.
  Write the account ID with its last four digits (`ACCT-…9012`).
- **App architecture**: find the entry points, routes, handlers, queues, stores, and outside calls.
  In a small repo, read them yourself. In a big one, launch 2 or 3 `Explore` agents in **one
  message**, `model: haiku`, one area each. Ask each one for parts and calls, each with
  `file:line`.
- **Flows**: read the handler for each step. A step you cannot find in the code goes in
  `assumptions`.

Ask only what you cannot default: which flows to draw, or who reads the diagram. Ask at most 3
numbered questions in one round, each with a recommended answer. Otherwise go on, and list what
you assumed in `assumptions`.

## 3. Write the spec

Write `docs/diagrams/<slug>.json` in the repo. For a refresh, edit the spec in place and keep
the ids. Follow every rule in `spec.md`: lanes and rows, one state for each part, a `source` on
each part, a flow step on a real edge, and no secrets.

## 4. Check and render

```bash
python3 -I <skill-dir>/scripts/diagram.py check docs/diagrams/<slug>.json
```

Fix every error and warning with the table in "Fix what check reports" in `spec.md`. Run it
again, up to 3 rounds. Report a warning that stays. Then:

```bash
python3 -I <skill-dir>/scripts/diagram.py page docs/diagrams/<slug>.json <scratchpad>/draw-infra/<slug>
python3 -I <skill-dir>/scripts/diagram.py md docs/diagrams/<slug>.json docs/diagrams/<slug>.md
```

For `drawio`:

```bash
python3 -I <skill-dir>/scripts/diagram.py drawio docs/diagrams/<slug>.json docs/diagrams/<slug>.drawio --png <scratchpad>/draw-infra/<slug>/drawio.png
```

**Done when** `check` prints `ok`, or only the warnings you will report, and the files exist.

## 5. Serve and look

Read `../serve-page/SKILL.md` (relative to this skill's folder, resolved with `readlink -f`), and
follow its §1 to §4 to serve `<scratchpad>/draw-infra/<slug>/index.html`.

When the Playwright MCP is loaded, open the page at 1440 and 390 wide. Screenshot the Diagram
tab and one step of each flow. Look for a label on a label, a label on a box, or an edge that is
hard to follow. Fix the spec (move a part to another row), and render again. Add `?v=<n>` to the
URL after a render, so the browser does not show the old copy. With modes, look at each mode:
click its switch. With trust marks, tick Trust boundaries and look again.

Without Playwright, take the screenshot with headless Chrome or Edge instead:
`bash <skill-dir>/scripts/screenshot.sh <scratchpad>/draw-infra/<slug>/index.html <scratchpad>/<slug>.png 1400 900`,
then read the PNG. It shows the first tab with the trust layer off, so for the trust layer copy
`index.html` to `trust.html` in the same folder, delete ` class="hide-trust"` from its `<body>`
tag, and take that. With neither tool, skip the look step and say so.

For `drawio`, read each PNG the script printed. Look for an empty icon square, a label on a
line, or a box outside its group. Fix the spec and run `drawio` again. When the script printed
`warn:` instead of a PNG, say so in the report.

## 6. Report

```markdown
**<title>**: <n> parts, <e> edges, <f> flows. <url>

- Spec: `docs/diagrams/<slug>.json`. Notes: `docs/diagrams/<slug>.md`. draw.io: `docs/diagrams/<slug>.drawio`
- Trust: <public parts, IAM roles, data stores marked, and the trust warnings left>
- Drift: <for update and check: the counts of Add, Change, Flag, Restore>
- Modes: <the mode titles>
- Not confirmed: <parts in the unconfirmed state, each with where it was named>
- Assumed: <the spec's assumptions>
- Check: ok | <the warnings left>
```

Leave out the lines with nothing in them. If you drew no flows, end with: *"Add flows for <the
two or three main scenarios>?"* Stop the server when the user says they are done.

## 7. Update and check a spec

`update <name>` and `check [<name>]` keep `docs/diagrams/<name>.json` true to the repo. They need
`ref` on the built parts. A spec without refs: say so, and offer to add them (run `--refs`, match
each part by its `source`). Do not guess a ref.

1. Run `python3 -I <skill-dir>/scripts/diagram.py diff docs/diagrams/<name>.json <repo-root>`. For
   `check` with no name, run it for each spec in `docs/diagrams/`.
2. **check**: also run `diagram.py check` on the spec. Report the diff tables, the trust findings,
   and the counts. **Write nothing.** End with the next step: `update <name>` when there is
   drift, otherwise "no drift".
3. **update**: show the diff tables, then **ask before writing**. The user can accept all, accept
   some, or drop a flagged part by name. Apply what they accept to the spec by the table in
   [Refs and drift](references/spec.md#refs-and-drift). Keep every id. Set `updated` to today.
   Then run sections 4 to 6.
4. A part flagged gone stays in the spec as `removed`. Never delete it without a yes.

The diff covers parts only. After an Add or a Flag, read the edges again yourself.

## Use from another skill

A skill that shows infra or architecture uses this script, and does not draw its own SVG:

1. Get the facts with `scripts/infra-inventory.py <repo>`. Write a spec by `references/spec.md`.
   A read-only skill writes the spec to its own scratchpad folder, never to the repo.
2. Run `scripts/diagram.py check <spec>`, and fix it.
3. Then do one of these:
   - **A page of its own**: `diagram.py page <spec> <dir>`.
   - **Inside the skill's own page**: `diagram.py svg <spec> --uid <unique id>` for each figure,
     and `diagram.py css` once in the page's `<style>`. `--upto N` draws the first N lanes, at
     their final positions, for a build-up frame. `--flow <id> --step <k>` draws one flow step.
     `--mode <id>` draws one mode of a spec with modes (the first by default). `--icons` prints the
     hidden `<svg>` of AWS icon symbols first (once per page, when the icon cache exists).
     `--narrow` (AWS style) stacks the columns into one, for a phone. A Python caller can use
     `responsive()`, which gives the wide SVG and the narrow one, and shows the narrow one when
     its box is narrower than the wide SVG.
     A spec with trust marks shows them unless `<body>` has the class `hide-trust`. Put
     `<input type="checkbox" data-layer="trust">` in the page to toggle it.
     Each SVG comes in a scroll box that keeps it readable on a phone. The page defines the
     theme variables (`--bg`, `--fg`, `--muted`, `--line`, `--card`, `--accent`,
     `--accent-soft`, `--amber`, `--red`, `--ok`), as `page-rules.md` asks.

Today `teach` uses it for infra subjects and the phase page, `phase` renders `map.json` with
it (`render-board.py` imports `diagram.py`), and `serve-page`'s page rules send every page skill
here for infra and architecture figures.

## Rules

- Never commit, push, or stage. Write only `docs/diagrams/<slug>.json`, `.md`, and `.drawio`
  (on ask), and the page and PNGs in the scratchpad. `fetch` writes to `~/.cache/draw-infra/`
  only, and never to a repo.
- Redact account IDs (`ACCT-…9012`). `check` refuses a bare 12-digit number.
- Before `update` writes the spec, show the diff and get a yes in this chat.
- A part that no file shows is `planned` (with its doc as the source) or `unconfirmed`. Never
  `built`.
- No secrets in the spec, the page, or the Markdown. `check` refuses the common shapes.
- The page loads nothing from a CDN. It is one file, with the serve-page `base.css`, `theme.css`,
  and `dynamic.js` inline, and the theme fonts in `fonts/` next to it.
