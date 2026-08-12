#!/usr/bin/env bash
# Smoke checks for the editor defaults helpers.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

fail() {
  printf 'smoke: %s\n' "$1" >&2
  exit 1
}

printf 'json parses\n'
python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$REPO/config/defaults.json"

printf 'clean tree passes\n'
mkdir -p "$WORK/clean"
cp "$REPO/.editorconfig" "$WORK/clean/.editorconfig"
printf 'alpha\nbeta\n' > "$WORK/clean/notes.txt"
if ! "$REPO/bin/editor-audit.sh" --quiet "$WORK/clean"; then
  fail "clean tree reported findings"
fi

printf 'crlf and trailing space are caught\n'
mkdir -p "$WORK/dirty"
cp "$REPO/.editorconfig" "$WORK/dirty/.editorconfig"
printf 'alpha \r\nbeta' > "$WORK/dirty/bad.txt"
if "$REPO/bin/editor-audit.sh" --quiet "$WORK/dirty"; then
  fail "dirty tree passed"
fi

printf 'apply refuses to overwrite\n'
mkdir -p "$WORK/target"
printf 'root = true\n' > "$WORK/target/.editorconfig"
if "$REPO/bin/editor-apply.sh" "$WORK/target" 2>/dev/null; then
  fail "apply overwrote without --force"
fi

printf 'apply writes with force\n'
"$REPO/bin/editor-apply.sh" --force "$WORK/target" >/dev/null
grep -q 'indent_size = 2' "$WORK/target/.editorconfig" || fail "missing default indent"

printf 'smoke: ok\n'
