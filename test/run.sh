#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

root=$(cd "$(dirname "$0")/.." && pwd)
grammar_url=$(sed -nE '/^\[grammars\.kriol\]/,/^\[/ s/^repository = "(.*)"/\1/p' "$root/extension.toml")
grammar_rev=$(sed -nE '/^\[grammars\.kriol\]/,/^\[/ s/^rev = "(.*)"/\1/p' "$root/extension.toml")
grammar_dir="$root/.cache/kriol-tree-sitter"
tree_sitter="$root/node_modules/.bin/tree-sitter"

fail() {
  echo "$1" >&2
  exit 1
}

[[ "$grammar_url" =~ ^https://github\.com/[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] ||
  fail "grammar repository must be an https://github.com URL: '$grammar_url'"
[[ "$grammar_rev" =~ ^[0-9a-f]{40}$ ]] ||
  fail "grammar rev must be a full commit SHA: '$grammar_rev'"
[ -x "$tree_sitter" ] || fail "tree-sitter CLI missing: run bun install"

if [ ! -d "$grammar_dir/.git" ]; then
  git clone --quiet -- "$grammar_url" "$grammar_dir"
fi
git -C "$grammar_dir" remote set-url origin "$grammar_url"
git -C "$grammar_dir" fetch --quiet origin "$grammar_rev"
git -C "$grammar_dir" checkout --quiet --force "$grammar_rev" --

fixtures=("$root"/test/fixtures/*.kr)
[ "${#fixtures[@]}" -gt 0 ] || fail "no fixtures in test/fixtures"

failures=0
assertions=0
cd "$grammar_dir"

for fixture in "${fixtures[@]}"; do
  if ! "$tree_sitter" parse --quiet "$fixture" >/dev/null 2>&1; then
    echo "parse error: $(basename "$fixture")"
    failures=$((failures + 1))
  fi
done

for query in "$root"/languages/kriol/*.scm; do
  for fixture in "${fixtures[@]}"; do
    if ! "$tree_sitter" query "$query" "$fixture" >/dev/null 2>&1; then
      echo "query error: $(basename "$query") on $(basename "$fixture")"
      failures=$((failures + 1))
    fi
  done
done

captures() {
  "$tree_sitter" query "$root/languages/kriol/$1.scm" "$2" 2>/dev/null |
    sed -nE 's/^ *capture: [0-9]+ - ([a-z_.0-9]+), start: \(([0-9]+), ([0-9]+)\).*text: `(.*)`$/\2:\3 \1 \4/p' || true
}

check_captures() {
  local list=$1 must_match=$2
  local name fixture query actual
  name=$(basename "${list%.*}")
  fixture="$root/test/fixtures/${name%.*}.kr"
  query=${name##*.}
  if [ ! -f "$fixture" ] || [ ! -f "$root/languages/kriol/$query.scm" ]; then
    echo "no fixture or query for $(basename "$list")"
    failures=$((failures + 1))
    return
  fi
  actual=$(captures "$query" "$fixture")
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    assertions=$((assertions + 1))
    if grep -qxF "$line" <<<"$actual"; then
      [ "$must_match" = yes ] && continue
      echo "unexpected $query capture in $(basename "$fixture"): $line"
    else
      [ "$must_match" = no ] && continue
      echo "missing $query capture in $(basename "$fixture"): $line"
    fi
    failures=$((failures + 1))
  done <"$list"
}

for expected in "$root"/test/expected/*.txt; do
  check_captures "$expected" yes
done

for unexpected in "$root"/test/expected/*.absent; do
  check_captures "$unexpected" no
done

[ "$assertions" -gt 0 ] || fail "no capture assertions in test/expected"

if [ "$failures" -gt 0 ]; then
  fail "$failures failure(s) in $assertions assertion(s)"
fi

echo "queries ok: $assertions assertion(s)"
