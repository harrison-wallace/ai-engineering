# Diagram spec

One drawing grammar for every infra and architecture picture: self-hosted Docker hosts, AWS,
Kubernetes, and app services (APIs, workers, queues, LLM calls, agents). You write a JSON spec.
`scripts/diagram.py` does the layout, the routing, and the SVG, so no coordinate is ever guessed.
`phase`'s `docs/plans/map.json` is a spec too, with its own `slices` and `decisions` keys.

## Contents

- [Source of truth](#source-of-truth)
- [The spec](#the-spec)
- [Boundaries](#boundaries)
- [Lanes and rows](#lanes-and-rows)
- [Parts](#parts)
- [Edges](#edges)
- [States](#states)
- [Flows](#flows)
- [Modes](#modes)
- [AWS style](#aws-style)
- [draw.io](#drawio)
- [Audience](#audience)
- [Trust boundaries](#trust-boundaries)
- [Refs and drift](#refs-and-drift)
- [Fix what check reports](#fix-what-check-reports)

## Source of truth

- Draw a **built** part only when a file defines it today. For infra, run
  `scripts/infra-inventory.py <repo>`. It lists compose services, `docker run` flags from
  Jenkinsfiles, Caddy routes, Terraform resources and references, k8s objects, and workflows.
  For app parts, cite the file that starts the service, defines the route, or makes the call.
- Draw a **building** or **planned** part only when a phase doc, an ADR, a design doc, or the user
  names it. Put that source in `source`.
- A part you think exists but cannot find in a file is `unconfirmed`. Never draw a guess as built.
- Terraform edges in the inventory are **references** (A reads an attribute of B). They are not
  traffic. Turn them into traffic edges only where the resource types say so: API Gateway
  integration → Lambda, event source mapping → queue → Lambda, event rule → target.
- Leave out plumbing that adds no meaning at the diagram's zoom: route table associations, public
  access blocks, ownership controls, policy attachments. Name them in `assumptions` instead.
- A flow step happens in the code. Read the handler before you write the step. A step you cannot
  find in the code goes in `assumptions`, not in the flow.
- Never put a secret, a token, or a password in the spec. `check` refuses one. Hostnames,
  internal IPs, and ports are fine, and the page warns about them.
- Write an AWS account ID with its last four digits only: `ACCT-…9012`. `check` refuses a bare
  12-digit number.

## The spec

```json
{
  "title": "Checkout", "scope": "How an order reaches the warehouse", "updated": "2026-11-21",
  "boundaries": {"aws": {"label": "AWS · eu-west-2"}, "vpc": {"label": "VPC · 10.0.0.0/16"}},
  "parts": [
    {"id": "web", "label": "Browser", "kind": "client", "lane": "clients", "row": 0},
    {"id": "api", "label": "Orders API", "sub": "FastAPI · :8000", "kind": "compute",
     "lane": "compute", "row": 0, "boundary": ["aws", "vpc"], "state": "built",
     "caption": "Takes orders and puts them on the queue.", "source": "services/orders/main.py"}
  ],
  "edges": [{"from": "web", "to": "api", "label": "HTTPS :443", "kind": "request"}],
  "flows": [{"id": "place-order", "title": "Place an order", "note": "The happy path.",
             "steps": [{"from": "web", "to": "api", "title": "Submit the cart",
                        "label": "POST /orders", "detail": "One sentence.",
                        "payload": "{\n    \"items\": [...]\n}"}]}],
  "deploy": ["build", "test", "push", "deploy"],
  "assumptions": ["The payment provider retries webhooks. Not checked."]
}
```

Required: each part's `id`, `lane`, and `row`, and each edge's `from` and `to`. Everything else
is optional. `sub` is the second line in the box: the image, runtime, port, or engine. `caption`
shows on hover and in the parts table. `deploy` draws the pipeline stages as a strip above the
diagram.

## Boundaries

Boundaries are nested rounded rectangles. A part's `boundary` lists them from the outside in, and
`boundaries` gives each one its label. Draw only the levels the system uses.

| Stack | Nesting, outside in | Notes |
|---|---|---|
| Self-hosted Docker | LAN → host → Docker network (`proxy`, app network) → container | Host processes (a Python sidecar, a systemd service, Jenkins on the host) sit inside the host box but outside every network box. A bind mount or named volume sits under its container, in the data lane. Other LAN machines (a NAS, Pi-hole, a router) are boxes inside the LAN, outside the host. |
| AWS | account → region → VPC → AZ → subnet (public, private) → resource | S3, DynamoDB, Lambda (outside a VPC), API Gateway, SQS, SNS, EventBridge, Route 53, CloudWatch, SSM, and ECR sit in the region box, outside the VPC. Route 53 and CloudFront sit at the edge, outside the region. |
| Kubernetes | cluster → namespace → workload (Deployment, StatefulSet, CronJob) | Service and Ingress sit at the namespace's edge, in front of their workloads. ConfigMaps and Secrets go in the `sub` line or the caption, not in boxes. |
| App services | system → service or process | Use a boundary for one deployable unit (a monorepo app, a worker pool). Leave it out when every part deploys on its own. |
| Mixed | Each stack's boundary side by side, with labelled edges between them | For example, a home host that pushes backups to S3. |

Label a boundary with its kind and name: `HOST · DEV-BOX`, `NETWORK · PROXY`, `VPC · 10.0.0.0/16`.
For AWS, add `"kind"` to the boundary, and both the page and the draw.io file draw it in the AWS
group style (its colour, dash, and group icon): `aws-cloud`, `account`, `region`, `vpc`, `az`,
`public-subnet`, `private-subnet`, `security-group`, or `on-prem`.

For an AWS network, follow the AWS convention: a subnet is a boundary (`public-subnet` or
`private-subnet`) nested in its AZ, not a part. Put what runs in the subnet inside it. When a
subnet holds nothing yet, put a `route_table` part in it for the table it uses.
Keep the parts of one boundary in one block of lanes and rows. `check` warns when two sibling
boundaries overlap.

## Lanes and rows

Lanes run left to right, in the order a request travels. Leave a lane out when it is empty.

| Lane | Holds |
|---|---|
| `clients` | Users, browsers, phones, CLIs, other systems that call in, the internet |
| `edge` | Caddy, Cloudflare Tunnel, a load balancer, API Gateway, Ingress, CloudFront, DNS, a BFF |
| `compute` | Containers, host processes, EC2, Lambda, pods, services, workers, agents, LLM calls |
| `data` | SQLite files, Postgres, Redis, volumes, S3, DynamoDB, vector stores, queues, topics |
| `external` | Third-party APIs: a broker, a market data API, Telegram, Stripe, an LLM API, an IdP |

`row` is the order inside a lane, from 0 at the top. Parts that talk to each other sit on the same
row or the next one, so their edge is one straight line. Put read-heavy parts above and
write-heavy parts below, and one-shot jobs (seed, cron, migration) on the last row. Keep each lane
to six parts. Group more into one part with a count ("12 Lambda functions") and list them in its
caption. Keep the diagram to 20 parts. Split a bigger system into two specs.

## Parts

| `kind` | Shape | `sub` line |
|---|---|---|
| `client` | Pill | Device or app |
| `edge` | Box with a thick left bar | The hostnames or routes it serves |
| `compute` | Plain box (the default) | Image, runtime, or model, and the port |
| `data` | Box with a drum line | Engine and where the data lives (`SQLITE · /app/data`) |
| `queue` | Box with a notched right side | Queue, topic, or event bus kind |
| `schedule` | Box with a clock | The schedule (`HOURLY`, `0 2 * * *`) |
| `external` | Dashed grey box | The service |

`icon` (optional) puts the AWS icon in the part's box, on the page and in the draw.io file, by its
draw.io name:
`lambda`, `api_gateway`, `s3`, `dynamodb`, `sqs`, `sns`, `eventbridge`, `step_functions`, `rds`,
`aurora`, `elasticache`, `ecs`, `fargate`, `eks`, `ec2`, `cloudfront`, `route_53`, `alb`,
`cognito`, `secrets_manager`, `cloudwatch`, `bedrock`, and the rest of `drawio.py`'s `ICONS`.
Common names (`opensearch`, `msk`, `kms`, `ssm`, `dynamodb_table`) map to the right icon. `check`
warns about a name it does not know. VPC parts: `internet_gateway`, `nat_gateway`, `route_table`,
`network_access_control_list`, `endpoints`, `peering`, `transit_gateway`, `transit_gateway_attachment`,
`vpn_gateway`, `customer_gateway`, `vpn_connection`, `elastic_network_interface`,
`elastic_ip_address`, `flow_logs`. On the page, icons use the official cache after
`scripts/aws-icons.py fetch` (when present, subject to AWS icon terms) and otherwise fall back to
`assets/aws-icons.json`, which `scripts/aws_icons.py` harvests from draw.io once (run it again only
after adding a name to `ICONS`). A name with no AWS icon (`user`, `client`) is drawn as a plain box.

`ref` (optional) is the part's identity in `infra-inventory.py --refs`, such as `compose:api`.
See [Refs and drift](#refs-and-drift).

An LLM, an embedding model, or an agent is `compute`. Say which in `sub` (`LLM · claude-sonnet-5-5`).
IAM roles, security groups, env files, and secrets are not parts. Name them in the caption, and
never print a secret's value.

## Edges

| `kind` | Line | `label` |
|---|---|---|
| `request` (default) | Solid, arrow at the receiver | Protocol and port, or the route: `HTTPS :443`, `POST /ask` |
| `data` | Thick, no arrow, ends on the store | `READ/WRITE`, `WRITE` |
| `event` | Dotted, arrow | The event: `ON FILL`, `S3 PUT` |
| `deploy` | Dashed and thin | The stage that does it: `BUILD + RUN` |
| `scrape` | Sparse dots | `SCRAPE :9100` |

Point an edge from the caller to the callee. One edge per pair is enough: a flow step can run it
backwards for a reply. Labels are short. Write them as people say them: `HTTPS :443`,
`POST /ask`, `read/write`.

## States

Every part and edge has one `state`. The page gets a toggle for each state that is used.

| `state` | Use for | Looks like |
|---|---|---|
| `built` (default) | In the files today | Solid |
| `building` | The current slice or change adds or changes it | Accent colour, light fill |
| `planned` | A later slice, phase, or design adds it | Dashed, muted |
| `removed` | A change takes it away | Built, with a red strike |
| `unconfirmed` | Named somewhere, not found in the files | Dotted grey, with `?` |

## Flows

A flow is one scenario, in order: a login, a query, an ingest, a deploy. Each flow gets its own
tab: a stepper that lights up one hop per step and sends a packet along it, dims the parts the flow does not use, and shows
the step's title, route, detail, and payload under the diagram. Play steps through the flow on
its own. A reply step runs the packet backwards. Without flows the page has no motion, so a
spec meant to explain behaviour needs at least one.

- `id`: lower case and dashes. `title`: what the user would call it, with the route when there
  is one: `Ask (POST /ask)`.
- Each step is one handoff: `from` sends something to `to`. A reply is a step from the callee
  back to the caller. A step with `from` equal to `to` is internal work (`build`, `embed`).
- Every step needs an edge between its two parts, in either direction. `check` says when one is
  missing.
- `label` replaces the edge label on that step. `detail` is one to three sentences.
- `payload` is the shape of what moves, trimmed: 4-space indent, no headers, no boring fields,
  10 lines at most. Never a real token. Write `<token>`.
- Keep a flow to 12 steps, and a spec to 6 flows. More flows means a second diagram.
- A different deployment shape (dev and prod, v1 and v2) is a mode, not a flow. See [Modes](#modes).

## Modes

Use modes when one system runs in two or more shapes that a reader compares: dev and prod, v1
and v2, before and after a migration. The page gets a switch in its header, and the draw.io file
gets one page per mode. Every part keeps its place in every mode.

```json
"modes": [{"id": "dev", "title": "Dev (laptop)"}, {"id": "prod", "title": "Prod"}],
"parts": [
  {"id": "caddy", "only": ["prod"], ...},
  {"id": "api", "sub": "FastAPI · :8000", "per_mode": {"dev": {"sub": "uvicorn --reload · :8000"}}, ...}
],
"flows": [{"id": "ask", "only": ["prod"], ...}]
```

- `modes`: 2 to 4, each with an `id` (lower case and dashes) and a `title`. The first is shown
  first.
- `only` on a part, an edge, or a flow: the modes it is in. Leave it out for every mode. An edge
  shows only where both of its ends are.
- `per_mode` on a part changes its `label`, `sub`, `caption`, or `source` in that mode. On an
  edge, it changes the `label`.
- A flow runs in every mode unless it has `only`, and each of its steps needs parts that are in
  all of the flow's modes. `check` says when a step uses a part that a mode leaves out.
- When the two shapes share less than half their parts, draw two specs instead.

## AWS style

Add `"style": "aws"` at the top of a spec to draw an AWS diagram the way AWS reference
architectures do. There is no formal AWS diagram standard, but these conventions are near
universal (AWS Architecture Icons usage notes, AWS reference architecture diagrams, and the AWS
Networking Best Practices conventions page, aws.github.io/aws-networking-best-practices):

| Convention | What the script does |
|---|---|
| Official icons, unmodified, used only for what they are | Parts draw the harvested AWS icons as published. Give every AWS part an `icon` |
| White background, dark text (`#16191F`) | The SVG has its own white panel, whatever the page theme |
| Short labels, centred under the icon, regular weight, 12 px or more | A part is its icon with `label` and `sub` centred under it, and no box |
| Nesting: AWS Cloud, Region, VPC, Availability Zone, Subnet, resources | Boundaries with an AWS `kind`, in that order. Subnets are boundaries, not parts |
| Internet and users at the top (north), internal resources lower (south) | Lanes run down the page: `clients` at the top, then `edge`, `compute`, `data`, `external` |
| Multi-AZ shown side by side (east to west) | Rows run across the page: put each AZ's parts on their own rows |
| Solid lines for primary paths, dashed for secondary or async, at least 1 pt, open arrows | `request` is solid, `event`, `deploy`, and `scrape` are dashed or dotted. Lines are 1.5 px with open arrowheads |
| Do not use colour as the only signal | States add a frame shape (dashed, dotted, red with a strike), not only a colour |
| Keep it simple: split a crowded diagram | The 20-part and 6-per-lane limits apply as usual |

In this style a `building` part has a blue label, and a `planned`, `removed`, or `unconfirmed`
part has a frame and, when planned, a faded icon. `built` parts are drawn plain, as AWS draws
them. Tier layout: put one tier per lane (public subnets in `compute`, private in `data`), and
one AZ per block of rows. Put the internet gateway in the region boundary but not the VPC, so it
sits on the VPC's edge. Leave edge labels off where a part's `sub` already says the route.

**On a phone.** Two AZs side by side are about 450 px wide, so a phone must shrink the labels
below 12 px or scroll. The narrow layout keeps them at 12 px: it stacks the columns into one,
in row order, and each tier of each column gets its own line. `diagram.py svg --narrow` draws
it. `responsive()` returns both SVGs in one box and swaps them with a container query, so the
narrow one shows only when the box is narrower than the wide SVG. Keep the parts of one AZ in
the same rows, so they stay together when the layout stacks them.

## draw.io

`diagram.py drawio <spec> <out.drawio> --png <out.png>` writes an editable draw.io file with the
same layout as the page, and exports a PNG of each page when the `drawio` CLI can run.

- Each boundary is a container, so moving it moves its parts. Edges keep their routes as
  waypoints. A part's caption and source are its tooltip.
- A spec with modes gives one page per mode, and one PNG per mode (`<out>-<mode>.png`).
- Flows, the build-up, and the deploy strip are on the page only.
- A snap install of draw.io reads only its own folder, so the script copies the file through
  `~/snap/drawio/current/draw-infra/`. With no display, it uses `xvfb-run`, or it skips the PNG
  and says so.

## Audience

- **Engineers** (the default): service names, protocols, ports, routes, engines.
- **Everyone else**: action words in labels and steps ("Stores the order", "Sends the email"),
  no ports or engines, and a flow for each thing a user does.

## Trust boundaries

For security work, mark the trust boundaries on the same diagram. The marks add no parts. They are
one layer: the page has a **Trust boundaries** checkbox, off until ticked, and the legend, the
Parts table's Trust column, and the Markdown's Trust section show only when the spec uses them.
The draw.io file does not carry them.

| Field | On | Meaning | Looks like |
|---|---|---|---|
| `trust: ["public"]` | part | Takes traffic from the internet | Red outline |
| `trust: ["public"]` | edge | The path carries internet traffic | Red dashed line |
| `trust: ["iam"]` and `role` | part | Assumes the role named in `role` | Amber badge `IAM <role>` |
| `trust: ["data"]` | part | A data store (a `data` part is one already) | Heavy outline |
| `encrypted: true` or `false` | data part | Say it only when a file shows it | Badge `ENCRYPTED` or `UNENCRYPTED` |

- Tag only what a file shows: a public listener or route, a role attached in Terraform or a
  manifest, a bucket's encryption block. A control you cannot find stays out, and goes in
  `assumptions` as "not confirmed".
- `role` is a name, never a policy body, key, or account ID.
- A spec with no `trust`, `role`, or `encrypted` field is drawn as before.
- `check` reports a public edge into a data store, a public edge into a compute part with no `iam`
  tag (an `edge`, `client`, or `external` part is the front door and is exempt), a data store
  marked public, and an `iam` tag with no `role`.

## Refs and drift

`ref` ties a part to the file that defines it, so a later run can tell what changed. Get the refs
from `python3 -I scripts/infra-inventory.py <repo> --refs`. It prints `ref<TAB>source` for each
compose service, Jenkins `docker run --name`, Caddy site, Terraform resource and module, and
Kubernetes object: `compose:api`, `caddy:shop.example.com`, `tf:aws_s3_bucket.logs`,
`tf:module.vpc`, `k8s:Deployment/web`, `docker-run:agent`.

`python3 -I scripts/diagram.py diff <spec> <repo-root>` compares the spec with those refs. It is
read-only and exits 1 when there is drift.

| Table | Case | What you do, after the user agrees |
|---|---|---|
| Add | A ref in the files that no part names | Add a part: pick its lane and row, and set `ref`, `source`, `state: built` |
| Change | A part's ref is in the files, in another file than its `source` | Update `source` (and `label` or `sub` if the file changed them) |
| Flag (gone) | A part's ref is not in the files, or its source file is gone | Set `state: removed`, and keep its old `source`. It is drawn with a red strike. Drop the part only when the user says so |
| Restore | A `removed` part's ref is in the files again | Set `state: built` |
| Keep | `planned`, `unconfirmed`, or `source: "manual"`, and clients and external services with no source | Leave it |
| Unlinked | A built part with no `ref` | Not drift. Offer to add the ref |

The diff covers parts only. The inventory has no stable ids for edges, so read the edges again
yourself when a part is added or flagged.

## Fix what check reports

`diagram.py check` exits 1 on an error and prints warnings. Fix both before you serve.

| Report | Fix |
|---|---|
| Two parts share a lane and row | Give one of them the next free row |
| An edge runs through a part | Move the part in the way to another row, or put the two ends on the same row |
| Boundaries overlap | Put each boundary's parts in their own block of lanes and rows |
| A lane has more than six parts, or the spec more than 20 | Group parts into one with a count, or split the spec |
| A flow step has no edge | Add the edge, or fix the step's `from` or `to` |
| Looks like a secret | Delete the value. Name the secret by its name only |
| A flow step uses a part that a mode leaves out | Give the flow `only`, or drop the part's `only` |
| An icon is not verified | Use a name from `ICONS` in `drawio.py`, or drop `icon` |
| Looks like an AWS account ID | Write `ACCT-…` and the last four digits |
| A public edge reaches a data store | Put a part with its own checks between them, or mark the edge unconfirmed in `assumptions` |
| A public edge has no `iam` note on its target | Tag the target `iam` with its `role`, or say in `assumptions` that the role is not confirmed |
| `trust` has an unknown tag, or `ref` is malformed | Use `public`, `iam`, `data`, and a ref from `infra-inventory.py --refs` |
