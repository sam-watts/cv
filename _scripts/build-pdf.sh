#!/bin/sh
# Builds the site and prints it to a PDF using the print styles.
#
#   ./_scripts/build-pdf.sh             public CV  -> sam-watts-cv.pdf (commit it with your changes)
#   ./_scripts/build-pdf.sh <version>   tailored   -> _variants/pdf/<version>.pdf (gitignored)
#
# A tailored version is _variants/<version>.yml, layered over _config.yml
# (see _variants/example.yml).
# Needs Docker and Google Chrome. (Lives in _scripts so Jekyll doesn't publish it.)
# Also run by .github/workflows/build-pdf.yml, which sets CHROME and CHROME_FLAGS.
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT="$ROOT/sam-watts-cv.pdf"
CONFIG="_config.yml"
if [ -n "$1" ]; then
  VARIANT=$(basename "$1" .yml)
  if [ ! -f "$ROOT/_variants/$VARIANT.yml" ]; then
    echo "No such version: _variants/$VARIANT.yml" >&2
    exit 1
  fi
  CONFIG="_config.yml,_variants/$VARIANT.yml"
  mkdir -p "$ROOT/_variants/pdf"
  OUT="$ROOT/_variants/pdf/$VARIANT.pdf"
fi
SITE=$(mktemp -d)
PORT=4567
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"

echo "Building site ($CONFIG)..."
# on Linux (e.g. CI), make the container write files as the current user
USER_ENV=""
if [ "$(uname)" = "Linux" ]; then USER_ENV="-e JEKYLL_UID=$(id -u) -e JEKYLL_GID=$(id -g)"; fi
docker run --rm --platform linux/amd64 $USER_ENV \
  -v "$ROOT":/srv/jekyll -v "$SITE":/out jekyll/jekyll:3.8 \
  sh -c "bundle install >/dev/null && jekyll build --config $CONFIG -d /out" >/dev/null

python3 -m http.server "$PORT" --directory "$SITE" >/dev/null 2>&1 &
SERVER=$!
trap 'kill $SERVER; wait $SERVER 2>/dev/null || true; rm -rf "$SITE"' EXIT
sleep 1

echo "Printing PDF..."
"$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --virtual-time-budget=5000 $CHROME_FLAGS \
  --print-to-pdf="$OUT" "http://localhost:$PORT/index.html" 2>/dev/null

echo "Wrote $OUT"
