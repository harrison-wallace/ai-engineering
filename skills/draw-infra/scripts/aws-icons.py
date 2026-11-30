#!/usr/bin/env python3
"""Fetch the official AWS Architecture Icons and emit inline <symbol> defs for a page.

Usage:
  aws-icons.py fetch                 download the package to the cache (needs network)
  aws-icons.py list [text]           list icon names that contain text
  aws-icons.py symbols <name>...     print one <svg> block of <symbol id="aws-<name>">

The package stays in the cache folder (AWS_ICONS_CACHE, default ~/.cache/draw-infra/aws-icons).
Never copy it into a repository. The AWS terms for the icons apply: use them in architecture
diagrams, do not alter them, do not imply AWS endorses the diagram. Names: service icons by
short name (lambda, s3, sqs), group icons (vpc, region, public-subnet), and resource icons as
res/<name>. A spec's `icon` names (the draw.io ones, `api_gateway`) work too.

diagram.py imports this file: ready(), symbol_defs(names), usable(name).
"""
import os
import re
import shutil
import sys
import urllib.request
import zipfile

CACHE = os.environ.get("AWS_ICONS_CACHE", os.path.expanduser("~/.cache/draw-infra/aws-icons"))
PAGE = "https://aws.amazon.com/architecture/icons/"
ALIAS = {
    "s3": "simple-storage-service", "sqs": "simple-queue-service", "sns": "simple-notification-service",
    "ses": "simple-email-service", "eks": "elastic-kubernetes-service", "ecs": "elastic-container-service",
    "ecr": "elastic-container-registry", "alb": "elastic-load-balancing", "nlb": "elastic-load-balancing",
    "elb": "elastic-load-balancing", "application-load-balancer": "elastic-load-balancing",
    "network-load-balancer": "elastic-load-balancing",
    "iam": "identity-and-access-management", "kms": "key-management-service", "apigw": "api-gateway",
    "ssm": "systems-manager", "firehose": "data-firehose", "kinesis-data-firehose": "data-firehose",
    "route53": "route-53", "vpc": "virtual-private-cloud-vpc", "msk": "managed-streaming-for-apache-kafka",
    "managed-streaming-for-kafka": "managed-streaming-for-apache-kafka",
    "opensearch": "opensearch-service", "elasticsearch-service": "opensearch-service",
    "cloudwatch-2": "cloudwatch", "certificate-manager-3": "certificate-manager",
    "ebs": "elastic-block-store", "efs": "efs", "sso": "iam-identity-center",
    "single-sign-on": "iam-identity-center", "acm": "certificate-manager", "apigateway": "api-gateway",
    "documentdb-with-mongodb-compatibility": "documentdb", "dynamodb-table": "dynamodb",
    "dynamodb-stream": "dynamodb", "elastic-file-system": "efs", "quicksight": "quick", "xray": "x-ray",
    "vpc-privatelink": "privatelink", "internet-gateway": "res/vpc-internet-gateway",
    "nat-gateway": "res/vpc-nat-gateway", "endpoint": "res/vpc-endpoints", "endpoints": "res/vpc-endpoints",
    "peering": "res/vpc-peering-connection", "vpc-peering": "res/vpc-peering-connection",
}


def norm(stem):
    s = re.sub(r"^(Arch|Res)_", "", stem)
    s = re.sub(r"_(16|32|48|64)(_Dark|_Light)?$", "", s)
    s = re.sub(r"^(Amazon|AWS)-", "", s)
    return s.replace("_", "-").lower()


_INDEX = None


def index():
    """{name: svg path} for the cached package, or {} when there is no cache."""
    global _INDEX
    if _INDEX is not None:
        return _INDEX
    found = {}
    for root, _, files in os.walk(CACHE) if os.path.isdir(CACHE) else []:
        for f in files:
            if not f.endswith(".svg") or "__MACOSX" in root:
                continue
            stem = f[:-4]
            if stem.startswith("Arch_") and stem.endswith("_48"):
                found.setdefault(norm(stem), os.path.join(root, f))
            elif stem.startswith("Res_") and stem.endswith("_48") and "_Light" not in stem:
                found.setdefault("res/" + norm(stem), os.path.join(root, f))
            elif "Group-Icons" in root and stem.endswith("_32"):
                found.setdefault(norm(stem), os.path.join(root, f))
    _INDEX = found
    return found


def ready():
    """True when the icon package is in the cache."""
    return bool(index())


def lookup(name):
    """(path, why): the svg path for a name, or (None, the reason it did not resolve)."""
    idx = index()
    key = str(name).lower().replace("_", "-")
    key = ALIAS.get(key, key)
    if key in idx:
        return idx[key], ""
    hits = [k for k in idx if key in k and not k.startswith("res/")]
    if len(hits) == 1:
        return idx[hits[0]], ""
    return None, "no match" if not hits else "several matches: " + ", ".join(sorted(hits)[:8])


def usable(name):
    return lookup(name)[0] is not None


def sym_id(name):
    return "aws-" + re.sub(r"[^a-z0-9]+", "-", str(name).lower().replace("_", "-")).strip("-")


def symbol(name, path):
    s = open(path, encoding="utf-8").read()
    vb = re.search(r'viewBox="([^"]+)"', s).group(1)
    inner = re.search(r"<svg[^>]*>(.*)</svg>", s, re.S).group(1)
    inner = re.sub(r"<title>.*?</title>|<desc>.*?</desc>|\sid=\"[^\"]*\"", "", inner, flags=re.S)
    inner = re.sub(r"\s+", " ", inner).strip()
    return f'<symbol id="{sym_id(name)}" viewBox="{vb}">{inner}</symbol>'


def symbol_defs(names):
    """One hidden <svg> of <symbol>s for the names that resolve, or "" when none do."""
    defs, seen = [], set()
    for n in names:
        path, _ = lookup(n)
        if path and sym_id(n) not in seen:
            seen.add(sym_id(n))
            defs.append(symbol(n, path))
    if not defs:
        return ""
    return f'<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>{"".join(defs)}</defs></svg>'


def fetch():
    html = urllib.request.urlopen(PAGE, timeout=30).read().decode("utf-8", "replace")
    m = re.search(r"https://[^\"']+Icon-package[^\"']+\.zip", html)
    if not m:
        sys.exit("Could not find the icon package link on " + PAGE)
    os.makedirs(CACHE, exist_ok=True)
    tmp = os.path.join(CACHE, "p.zip")
    with urllib.request.urlopen(m.group(0), timeout=300) as r, open(tmp, "wb") as out:
        shutil.copyfileobj(r, out)
    with zipfile.ZipFile(tmp) as z:
        z.extractall(CACHE, [n for n in z.namelist() if n.endswith(".svg") and "__MACOSX" not in n])
    os.remove(tmp)
    global _INDEX
    _INDEX = None
    print(f"Icons cached in {CACHE} ({len(index())} usable). Check the AWS icon terms before you share a page.")


def main():
    a = sys.argv[1:]
    if not a:
        print(__doc__)
        return 2
    if a[0] == "fetch":
        fetch()
        return 0
    if not ready():
        sys.exit("No icon cache. Run: aws-icons.py fetch")
    if a[0] == "list":
        for k in sorted(index()):
            if len(a) < 2 or a[1].lower() in k:
                print(k)
    elif a[0] == "symbols" and len(a) > 1:
        bad = [f"'{n}': {lookup(n)[1]}" for n in a[1:] if not usable(n)]
        if bad:
            sys.exit("\n".join(bad))
        print(symbol_defs(a[1:]))
    else:
        print(__doc__)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
