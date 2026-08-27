# eval-index

A tiny index generator for local evaluation reports. Point it at a YAML
manifest and get one static page with links, suites, timestamps, and notes.
No server, no dependency install.

## Why

Eval output tends to scatter across run directories. This keeps the entry
point stable: `bin/eval-index` scans the manifest, renders HTML, exits.

## Behavior

- Reads a small YAML subset: top-level `title`, `output`, and a `reports` list.
- Report fields: `name`, `path`, `url`, `suite`, `updated`, `summary`.
- Uses `url` for the link when present; falls back to `path`.
- Escapes HTML in every rendered field.
- Creates the output directory if needed.
- Fails on missing config, unknown flags, or malformed report entries.
- Unknown YAML keys are ignored so manifests can carry local notes.

## Usage

```sh
bin/eval-index --config config/index.yaml --output public/index.html
```

Override the page title:

```sh
bin/eval-index --config config/index.yaml --title "Nightly evals"
```

The default output is `public/index.html`. Default config is
`config/index.yaml`.

## Caveats

The parser is intentionally small. Nested YAML, anchors, block scalars, and
multi-line strings are not supported. Keep values on one line.

## Tests

```sh
tests/run.sh
```
