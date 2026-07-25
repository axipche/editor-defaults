#!/usr/bin/env bash
# Report whitespace drift against the repository .editorconfig.
set -eu

ROOT=.
QUIET=0

usage() {
  printf 'usage: %s [--quiet] [path]\n' "${0##*/}" >&2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --quiet) QUIET=1 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*) usage; exit 2 ;;
    *) ROOT=$1 ;;
  esac
  shift
done

CONFIG="$ROOT/.editorconfig"
if [ ! -f "$CONFIG" ]; then
  printf 'editor-audit: no .editorconfig under %s\n' "$ROOT" >&2
  exit 2
fi

findings=0

report() {
  findings=$((findings + 1))
  if [ "$QUIET" -eq 0 ]; then
    printf '%s: %s\n' "$1" "$2"
  fi
}

skip() {
  case "$1" in
    *.png|*.jpg|*.jpeg|*.gif|*.ico|*.zip|*.gz|*.pdf) return 0 ;;
    *) return 1 ;;
  esac
}

check_file() {
  file=$1
  if skip "$file"; then
    return 0
  fi
  if grep -q $'\r' "$file" 2>/dev/null; then
    report "$file" "crlf"
  fi
  if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then
    report "$file" "missing-final-newline"
  fi
  case "$file" in
    *.md) : ;;
    *)
      if grep -n '[[:blank:]]$' "$file" >/dev/null 2>&1; then
        report "$file" "trailing-whitespace"
      fi
      ;;
  esac
}

while IFS= read -r file; do
  check_file "$file"
done < <(find "$ROOT" -type f ! -path '*/.git/*' | sort)

if [ "$findings" -gt 0 ]; then
  printf 'editor-audit: %d finding(s)\n' "$findings" >&2
  exit 1
fi

printf 'editor-audit: clean\n'
exit 0
