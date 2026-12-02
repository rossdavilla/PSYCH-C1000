#!/bin/sh
# Rebuild a self-contained, 16:9 copy of one of this activity's pages.
#
#   ./tools/build-standalone.sh              index.html -> standalone.html
#   ./tools/build-standalone.sh demo.html    demo.html  -> demo-standalone.html
#
# Any further arguments are passed on to the bundler (try --help).
#
# The actual work is done by the build-standalone skill, which is shared across
# repos; this script only records the flags this particular activity needs.
# The source page is never modified.
set -e

HERE=$(cd "$(dirname "$0")/.." && pwd)
BUNDLER="$HOME/.claude/skills/build-standalone/scripts/bundle.py"

if [ ! -f "$BUNDLER" ]; then
  echo "Can't find the bundler at:" >&2
  echo "  $BUNDLER" >&2
  echo "It comes from the build-standalone skill in ~/.claude/skills/." >&2
  exit 1
fi

PAGE=index.html
if [ $# -gt 0 ]; then
  case "$1" in
    *.html) PAGE=$1; shift ;;
  esac
fi

if [ ! -f "$HERE/$PAGE" ]; then
  echo "No such page in this activity: $PAGE" >&2
  exit 1
fi

# index.html keeps the plain name; every other page is prefixed with its own.
BASE=$(basename "$PAGE" .html)
if [ "$BASE" = "index" ]; then
  OUT=standalone.html
else
  OUT="$BASE-standalone.html"
fi

exec python3 "$BUNDLER" "$HERE/$PAGE" \
  -o "$HERE/$OUT" \
  --design 720x405 \
  --assets img/faces --assets-var FACES \
  --replace "$HERE/tools/rewrites.json" \
  --extra-css "$HERE/tools/fit.css" \
  "$@"
