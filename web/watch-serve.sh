#!/usr/bin/env bash
# Run the Prolog file server and restart it whenever a .pl file in web/ changes.
#
# Usage (from anywhere; files are served from the repo root):
#   ./web/watch-serve.sh          # port 8000
#   ./web/watch-serve.sh 8080     # other port
#
# Changes under 2026/ need no restart: the server reads files on every request
# (no-cache), so a browser reload picks them up.
#
# Uses $SCRYER, else the source build in ~/src/scryer-prolog, else whatever
# scryer-prolog is on PATH (0.10.0's HTTP server is broken; needs newer).
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PORT="${1:-8000}"
SRC_BIN="$HOME/src/scryer-prolog/target/release/scryer-prolog"
if [[ -n "${SCRYER:-}" ]]; then :
elif [[ -x "$SRC_BIN" ]]; then SCRYER="$SRC_BIN"
else SCRYER=scryer-prolog
fi

snapshot() {
  stat -f '%m %N' "$ROOT"/web/*.pl 2>/dev/null
}

PID=""
stop() {
  if [[ -n "$PID" ]]; then
    kill "$PID" 2>/dev/null
    wait "$PID" 2>/dev/null
    PID=""
  fi
}
trap 'stop; exit 0' INT TERM

start() {
  stop
  clear
  printf '\033[2m%s  restarting web/serve.pl on port %s  (%s)\033[0m\n\n' \
    "$(date +%T)" "$PORT" "$SCRYER"
  (cd "$ROOT" && exec "$SCRYER" web/serve.pl -- "$PORT") &
  PID=$!
}

last="$(snapshot)"
start
while sleep 0.5; do
  now="$(snapshot)"
  if [[ "$now" != "$last" ]]; then
    last="$now"
    start
  fi
done
