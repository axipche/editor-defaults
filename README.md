# editor-defaults

Editor defaults for indentation and whitespace, with per-language overrides.
The entry point is `.editorconfig`; the shell helpers only audit and install it.

## What it does

- one `root = true` config, two-space default, four for Python and Rust
- tabs for Go and Makefiles, trailing whitespace trimmed except in Markdown
- `bin/editor-audit.sh` reports CRLF, trailing whitespace, missing final newline
- `bin/editor-apply.sh` drops the same config into another checkout
- `config/defaults.json` holds the profile names both helpers mirror

## Usage

```sh
bin/editor-audit.sh .
bin/editor-audit.sh --quiet ~/src/api
bin/editor-apply.sh --dry-run ../legacy
bin/editor-apply.sh --force ../legacy
```

Exit codes: `0` clean, `1` findings, `2` bad invocation or missing config.

## Caveats

- binary extensions are skipped by name, not sniffed
- Markdown keeps trailing whitespace because hard line breaks matter
- the audit reads file contents only; it never rewrites anything
- apply writes one flat config, it does not merge existing sections

## Tests

```sh
tests/smoke.sh
```

The smoke run builds throwaway trees under `mktemp -d`, so it is safe to run
from any checkout. It also checks `config/defaults.json` parses with the
Python standard library.
