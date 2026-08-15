# eval-index

A tiny index generator for local evaluation reports. Point it at a YAML
manifest and get one static page with links, suites, timestamps, and notes.

## Behavior

- Reads a small YAML subset: top-level `title`, `output`, and a `reports` list.
- Report fields: `name`, `path`, `url`, `suite`, `updated`, `summary`.
- Uses `url` for the link when present; falls back to `path`.
- Escapes HTML in every rendered field.
- Creates the output directory if needed.

## Usage

```sh
bin/eval-index --config config/index.yaml --output public/index.html
```
