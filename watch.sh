#!/usr/bin/env bash
# Re-run a Scryer goal whenever a .pl/.txt file in a year dir or utils.pl changes.
#
# Usage (from repo root):
#   ./watch.sh 2026/3.pl                 # runs solve(a, S), prints S
#   ./watch.sh 2026/3.pl b               # runs solve(b, S), prints S
#   ./watch.sh 2026/3.pl solveB          # runs solveB(S), prints S (older days)
#   ./watch.sh 2026/3.pl 'solve(b, S), write(S), nl'   # arbitrary goal
#   ./watch.sh 2026/3.pl -l              # only load the file (runs :- initialization goals)
set -u

ROOT="$(cd "$(dirname "$0")" && pwd)"
FILE="${1:?usage: watch.sh <year/dayN.pl> [a|b|pred|goal|-l]}"
ARG="${2:-a}"

# a/b -> solve(Part, S). Bare predicate name -> P(S). Anything else as-is.
if [[ "$ARG" == "-l" || "$ARG" == "--load" ]]; then
  GOAL="true"
elif [[ "$ARG" =~ ^[ab]$ ]]; then
  GOAL="solve($ARG, S), write(S), nl"
elif [[ "$ARG" =~ ^[a-z][A-Za-z0-9_]*$ ]]; then
  GOAL="$ARG(S), write(S), nl"
else
  GOAL="$ARG"
fi

DIR="$(cd "$ROOT/$(dirname "$FILE")" && pwd)"
BASE="$(basename "$FILE")"

snapshot() {
  stat -f '%m %N' "$ROOT/utils.pl" "$DIR"/*.pl "$DIR"/*.txt 2>/dev/null
}

# Milliseconds since epoch (macOS bash 3.2 has no $EPOCHREALTIME).
now_ms() {
  perl -MTime::HiRes=time -e 'printf "%d\n", time*1000'
}

run() {
  clear
  printf '\033[2m%s  %s  ?- %s\033[0m\n\n' "$(date +%T)" "$FILE" "$GOAL"
  local t0 t1
  t0="$(now_ms)"
  # cd so relative paths like '3e.txt' and '../utils.pl' resolve.
  (cd "$DIR" && timeout 30 scryer-prolog -g "$GOAL" -g halt "$BASE")
  local rc=$?
  t1="$(now_ms)"
  [[ $rc -eq 124 ]] && printf '\n\033[31mTIMEOUT (30s)\033[0m\n'
  printf '\n\033[36mtime: %d.%03ds\033[0m\n' $(( (t1 - t0) / 1000 )) $(( (t1 - t0) % 1000 ))
  printf '\n\033[2m-- watching for changes (Ctrl-C to quit) --\033[0m\n'
}

last="$(snapshot)"
run
while sleep 0.5; do
  now="$(snapshot)"
  if [[ "$now" != "$last" ]]; then
    last="$now"
    run
  fi
done
