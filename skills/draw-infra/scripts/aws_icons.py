#!/usr/bin/env python3
"""Harvest the official AWS icons from draw.io into ../assets/aws-icons.json, once.

diagram.py reads that file to draw AWS icons in the page SVG (parts with `icon`, and the group
icon of AWS boundaries), so a page needs no draw.io at run time. Run this again only when the icon
list in drawio.py changes. It needs the draw.io CLI and a display (or xvfb-run).

Usage: aws_icons.py [--out <file>]
"""
import json
import os
import re
import sys
import tempfile
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.realpath(__file__))
sys.path.insert(0, HERE)
from drawio import GROUPS, ICONS, export_png  # noqa: E402

SVG = "http://www.w3.org/2000/svg"
XLINK = "http://www.w3.org/1999/xlink"
ET.register_namespace("", SVG)
ET.register_namespace("xlink", XLINK)
SIZE, GROUP_W, GROUP_H = 32, 120, 60
KEEP = {"path", "rect", "ellipse", "circle", "polygon", "polyline", "line", "g"}


def source():
    """A .drawio with every icon (32x32) and every group icon, each on a known spot."""
    cells, spots = [], {}
    for i, (name, (pattern, colour)) in enumerate(sorted(ICONS.items())):
        x, y = (i % 10) * 60, (i // 10) * 60
        style = ("sketch=0;outlineConnect=0;dashed=0;html=1;aspect=fixed;" +
                 (f"fillColor={colour};strokeColor=#ffffff;shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.{name};"
                  if pattern == "svc" else f"fillColor={colour};strokeColor=none;shape=mxgraph.aws4.{name};"))
        cells.append((f"ic-{name}", style, x, y, SIZE, SIZE))
        spots[f"ic-{name}"] = (x, y)
    base = (len(ICONS) // 10 + 2) * 60
    groups = sorted({gr for gr, *_ in GROUPS.values() if gr})
    for i, gr in enumerate(groups):
        x, y = 0, base + i * 80
        style = (f"html=1;fillColor=none;strokeColor=#000000;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.{gr};"
                 + ("grStroke=0;" if gr == "group_security_group" else ""))
        cells.append((f"gr-{gr}", style, x, y, GROUP_W, GROUP_H))
        spots[f"gr-{gr}"] = (x, y)
    body = "".join(f'<mxCell id="{cid}" value="" style="{st}" vertex="1" parent="1">'
                   f'<mxGeometry x="{x}" y="{y}" width="{w}" height="{h}" as="geometry"/></mxCell>'
                   for cid, st, x, y, w, h in cells)
    xml = ('<mxfile><diagram id="icons" name="icons"><mxGraphModel><root><mxCell id="0"/>'
           f'<mxCell id="1" parent="0"/>{body}</root></mxGraphModel></diagram></mxfile>')
    return xml, spots


def clean(el):
    """Drop draw.io's light-dark() styles and pointer attributes, and anything that is not a shape."""
    for k in ("style", "pointer-events", "stroke-miterlimit"):
        el.attrib.pop(k, None)
    for child in list(el):
        if child.tag.split("}")[-1] not in KEEP:
            el.remove(child)
        else:
            clean(child)


def inner(g):
    return "".join(ET.tostring(c, encoding="unicode") for c in g).replace(f' xmlns="{SVG}"', "")




def harvest(svg_text, spots):
    root = ET.fromstring(svg_text)
    cells = {g.get("data-cell-id"): g for g in root.iter(f"{{{SVG}}}g") if g.get("data-cell-id")}
    # Find the export's shift from the first icon's bounding numbers: draw.io translates the whole
    # drawing by (border - min x, border - min y). Our cells start at (0, 0), so the shift is the border.
    shift = 10
    icons, groups, empty = {}, {}, []
    for cid, (x, y) in spots.items():
        g = cells.get(cid)
        if g is None:
            empty.append(cid)
            continue
        clean(g)
        kids = [c for c in g.iter() if c.tag.split("}")[-1] in ("path", "rect", "ellipse", "circle", "polygon")]
        if cid.startswith("gr-"):
            # The first shape is the group's own border. The rest is its icon.
            border = kids[0] if kids else None
            for parent in g.iter():
                if border is not None and border in list(parent):
                    parent.remove(border)
                    break
            if len(kids) < 2:
                empty.append(cid)
                continue
            text = inner(g)
            text = re.sub(r'(fill|stroke)="#(?!fff\b|ffffff\b)[0-9a-fA-F]{3,6}"', r'\1="currentColor"', text)
            groups[cid[3:]] = {"svg": f'<g transform="translate({-x - shift},{-y - shift})">{text}</g>', "size": 25}
        else:
            if not kids:
                empty.append(cid)
                continue
            icons[cid[3:]] = {"svg": f'<g transform="translate({-x - shift},{-y - shift})">{inner(g)}</g>',
                              "size": SIZE}
    return icons, groups, empty


def main(argv):
    out = os.path.join(HERE, "..", "assets", "aws-icons.json")
    if "--out" in argv:
        out = argv[argv.index("--out") + 1]
    xml, spots = source()
    with tempfile.TemporaryDirectory() as tmp:
        src, svg = os.path.join(tmp, "icons.drawio"), os.path.join(tmp, "icons.svg")
        with open(src, "w", encoding="utf-8") as fh:
            fh.write(xml)
        ok, msg = export_png(src, svg, fmt="svg")
        if not ok:
            print(f"aws_icons: {msg}", file=sys.stderr)
            return 1
        text = open(svg, encoding="utf-8").read()
    icons, groups, empty = harvest(text, spots)
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(out, "w", encoding="utf-8") as fh:
        json.dump({"note": "AWS Architecture Icons, harvested from draw.io by aws_icons.py. Do not edit.",
                   "icons": icons, "groups": groups}, fh, indent=1, sort_keys=True)
    print(f"{out}: {len(icons)} icons, {len(groups)} group icons")
    if empty:
        print("warn: drew nothing for " + ", ".join(sorted(empty)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
