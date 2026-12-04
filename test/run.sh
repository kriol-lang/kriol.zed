#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

root=$(cd "$(dirname "$0")/.." && pwd)
grammar_url=$(sed -nE '/^\[grammars\.kriol\]/,/^\[/ s/^repository = "(.*)"/\1/p' "$root/extension.toml")
grammar_rev=$(sed -nE '/^\[grammars\.kriol\]/,/^\[/ s/^rev = "(.*)"/\1/p' "$root/extension.toml")
grammar_dir="$root/.cache/kriol-tree-sitter"
tree_sitter="$root/node_modules/.bin/tree-sitter"

if [ ! -d "$grammar_dir/.git" ]; then
  git clone --quiet "$grammar_url" "$grammar_dir"
fi
git -C "$grammar_dir" fetch --quiet origin "$grammar_rev"
git -C "$grammar_dir" checkout --quiet --force "$grammar_rev"

failures=0
cd "$grammar_dir"

for fixture in "$root"/test/fixtures/*.kr; do
  if "$tree_sitter" parse --quiet "$fixture" >/dev/null 2>&1; then
    continue
  fi
  echo "parse error: $fixture"
  failures=$((failures + 1))
done

for query in "$root"/languages/kriol/*.scm; do
  for fixture in "$root"/test/fixtures/*.kr; do
    if ! "$tree_sitter" query "$query" "$fixture" >/dev/null 2>&1; then
      echo "query error: $(basename "$query") on $(basename "$fixture")"
      failures=$((failures + 1))
    fi
  done
done

highlight_captures() {
  "$tree_sitter" query "$root/languages/kriol/highlights.scm" "$1" 2>/dev/null |
    sed -nE 's/^ *capture: [0-9]+ - ([a-z.]+), start: \(([0-9]+), ([0-9]+)\).*text: `(.*)`$/\2:\3 \1 \4/p'
}

check_captures() {
  local list=$1 must_match=$2
  local fixture="$root/test/fixtures/$(basename "${list%.*}").kr"
  local actual
  actual=$(highlight_captures "$fixture")
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    if grep -qxF "$line" <<<"$actual"; then
      [ "$must_match" = yes ] && continue
      echo "unexpected capture in $(basename "$fixture"): $line"
    else
      [ "$must_match" = no ] && continue
      echo "missing capture in $(basename "$fixture"): $line"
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

if [ "$failures" -gt 0 ]; then
  echo "$failures failure(s)"
  exit 1
fi

echo "queries ok"
