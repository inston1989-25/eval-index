#!/usr/bin/env bash
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d)
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

mkdir -p "$TMP_DIR/reports" "$TMP_DIR/out"
printf '# Baseline\n' > "$TMP_DIR/reports/baseline.md"
printf '# Edge\n' > "$TMP_DIR/reports/edge.md"

cat > "$TMP_DIR/index.yaml" <<'YAML'
title: "Test evals"
output: "ignored/index.html"
reports:
  - name: "Baseline & smoke"
    path: "reports/baseline.md"
    url: "../reports/baseline.md"
    suite: "retrieval"
    updated: "2025-02-01"
    summary: "Top-k sweep"
  - name: "Edge cases"
    path: "reports/edge.md"
    suite: "safety"
    updated: "2025-02-03"
YAML

"$ROOT_DIR/bin/eval-index" --config "$TMP_DIR/index.yaml" --output "$TMP_DIR/out/index.html" >/dev/null

test -f "$TMP_DIR/out/index.html"
grep -q 'Test evals' "$TMP_DIR/out/index.html"
grep -q 'Baseline &amp; smoke' "$TMP_DIR/out/index.html"
grep -q 'href="../reports/baseline.md"' "$TMP_DIR/out/index.html"
grep -q 'href="reports/edge.md"' "$TMP_DIR/out/index.html"
grep -q 'safety' "$TMP_DIR/out/index.html"

"$ROOT_DIR/bin/eval-index" --config "$TMP_DIR/index.yaml" --output "$TMP_DIR/out/title.html" --title "Nightly evals" >/dev/null
grep -q '<title>Nightly evals</title>' "$TMP_DIR/out/title.html"

if "$ROOT_DIR/bin/eval-index" --config "$TMP_DIR/missing.yaml" >/dev/null 2>&1; then
  printf 'expected missing config failure\n' >&2
  exit 1
fi

cat > "$TMP_DIR/bad.yaml" <<'YAML'
reports:
  - name: "No path"
YAML
if "$ROOT_DIR/bin/eval-index" --config "$TMP_DIR/bad.yaml" >/dev/null 2>&1; then
  printf 'expected bad report failure\n' >&2
  exit 1
fi

printf 'ok\n'
