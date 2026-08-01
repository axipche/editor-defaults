#!/usr/bin/env bash
# Install the shared .editorconfig into a target checkout.
set -eu

DRY_RUN=0
FORCE=0
TARGET=

usage() {
  printf 'usage: %s [--dry-run] [--force] path\n' "${0##*/}" >&2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --force) FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) usage; exit 2 ;;
    *) TARGET=$1 ;;
  esac
  shift
done

if [ -z "$TARGET" ]; then
  usage
  exit 2
fi

DEST="$TARGET/.editorconfig"
if [ -f "$DEST" ] && [ "$FORCE" -eq 0 ]; then
  printf 'editor-apply: %s exists, use --force\n' "$DEST" >&2
  exit 2
fi

render() {
  cat <<'CONFIG'
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 2

[*.{py,pyi}]
indent_size = 4
max_line_length = 100

[*.rs]
indent_size = 4
max_line_length = 100

[*.{go,mod}]
indent_style = tab

[Makefile]
indent_style = tab

[*.md]
trim_trailing_whitespace = false
CONFIG
}

if [ "$DRY_RUN" -eq 1 ]; then
  render
  exit 0
fi

mkdir -p "$TARGET"
render > "$DEST"
printf 'editor-apply: wrote %s\n' "$DEST"
