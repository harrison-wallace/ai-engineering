#!/usr/bin/env bash
# Screenshot a local HTML page with headless Chrome or Chromium, so you can look at a diagram.
# Usage: screenshot.sh <page.html> <out.png> [width] [height]   (default 1400 x 900)
# Read-only for the page. Writes only <out.png>. Use a path outside the repo.
set -euo pipefail
page=${1:?page.html} out=${2:?out.png} w=${3:-1400} h=${4:-900}
[ -f "$page" ] || { echo "no such file: $page" >&2; exit 1; }
page=$(readlink -f "$page")
out=$(readlink -f "$(dirname "$out")")/$(basename "$out")

for b in chromium chromium-browser google-chrome google-chrome-stable; do
  if command -v "$b" >/dev/null 2>&1; then
    timeout 60 "$b" --headless --disable-gpu --no-sandbox --window-size="$w,$h" \
      --screenshot="$out" "file://$page" >/dev/null 2>&1
    echo "$out"; exit 0
  fi
done

# WSL: use the Windows Chrome or Edge
for b in "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe" \
         "/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"; do
  if [ -x "$b" ] && command -v wslpath >/dev/null 2>&1; then
    wpage=$(wslpath -m "$page"); wout=$(wslpath -w "$out")
    timeout 60 "$b" --headless --disable-gpu --window-size="$w,$h" \
      --screenshot="$wout" "file:///$wpage" >/dev/null 2>&1 || true
    [ -s "$out" ] && { echo "$out"; exit 0; }
  fi
done
echo "no headless Chrome or Chromium found" >&2
exit 1
