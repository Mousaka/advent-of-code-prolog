#!/usr/bin/env bash
# Build Scryer Prolog to WebAssembly and copy the package into web/scryer/.
#
#   ./web/build-scryer.sh            # newest known-good wasm build (see GOOD below)
#   ./web/build-scryer.sh master     # bleeding edge
#   ./web/build-scryer.sh pr:3529    # a Codeberg pull request's head
#   ./web/build-scryer.sh <commit>   # any commit or tag
#
# wasm status as of 2026-12-04 (found by git bisect):
#   34ac85b (2025-07-07)  newest commit that works in the browser
#   then ~60 commits that don't compile for wasm (heap/partial-string rewrite)
#   v0.10.0               compiles, but MachineBuilder.build() crashes
#                         ("memory access out of bounds")
#   master                doesn't compile for wasm32 (u32/u64 type errors)
#   PR !3529 (ecc4565, 2026-12-04, "Fix compilation on wasm32", by Skgland)
#                         compiles AND runs: day 3 matches native. See
#                         https://codeberg.org/mthom/scryer-prolog/issues/3196
#   Once !3529 is merged, `master` should work and can become the default.
#
# Needs: git, Rust (rustup, latest stable), wasm-pack, and Homebrew LLVM
# (brew install llvm): the `ring` crate has C code, and Apple's clang cannot
# compile C to wasm32.
set -euo pipefail

SRC="${SCRYER_SRC:-$HOME/src/scryer-prolog}"
OUT="$(cd "$(dirname "$0")" && pwd)/scryer"
GOOD=pr:3529
REV="${1:-$GOOD}"

for tool in git cargo wasm-pack; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

LLVM="$(brew --prefix llvm 2>/dev/null || true)/bin"
[[ -x "$LLVM/clang" ]] || { echo "missing: Homebrew LLVM (brew install llvm)" >&2; exit 1; }
export CC_wasm32_unknown_unknown="$LLVM/clang"
export AR_wasm32_unknown_unknown="$LLVM/llvm-ar"

if [[ -d "$SRC/.git" ]]; then
  git -C "$SRC" fetch --quiet origin
else
  mkdir -p "$(dirname "$SRC")"
  git clone https://codeberg.org/mthom/scryer-prolog "$SRC"
fi

git -C "$SRC" fetch --quiet --tags origin
if [[ "$REV" == pr:* ]]; then
  N="${REV#pr:}"
  git -C "$SRC" fetch --quiet origin "pull/$N/head"
  git -C "$SRC" checkout --quiet --detach FETCH_HEAD
elif [[ "$REV" == master ]]; then
  git -C "$SRC" checkout --quiet master
  git -C "$SRC" merge --quiet --ff-only origin/master
else
  git -C "$SRC" checkout --quiet "$REV"
fi
echo "building $REV"


rustup target add wasm32-unknown-unknown >/dev/null 2>&1 || true

# Default features are not supported on wasm.
(cd "$SRC" && wasm-pack build --target web -- --no-default-features)

rm -rf "$OUT"
mkdir -p "$OUT"
cp -R "$SRC"/pkg/. "$OUT"/       # .js, .wasm, .d.ts and snippets/
echo "$REV $(git -C "$SRC" log -1 --format='%H %cs')" > "$OUT/VERSION"
echo "built: $(cat "$OUT/VERSION")"
echo "into:  $OUT"
