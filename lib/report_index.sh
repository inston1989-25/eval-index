# shellcheck shell=bash

INDEX_TITLE="Eval reports"
INDEX_OUTPUT=""
REPORT_COUNT=0
REPORT_NAMES=()
REPORT_PATHS=()
REPORT_URLS=()
REPORT_SUITES=()
REPORT_UPDATED=()
REPORT_SUMMARIES=()

die() {
  printf 'eval-index: %s\n' "$*" >&2
  exit 1
}

trim() {
  local value=$1
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

unquote() {
  local value=$1
  value=$(printf '%s' "$value" | tr -d '"')
  printf '%s' "$value"
}

set_report_field() {
  local idx=$1 key=$2 value=$3
  case "$key" in
    name) REPORT_NAMES[$idx]=$value ;;
    path) REPORT_PATHS[$idx]=$value ;;
    url) REPORT_URLS[$idx]=$value ;;
    suite) REPORT_SUITES[$idx]=$value ;;
    updated) REPORT_UPDATED[$idx]=$value ;;
    summary) REPORT_SUMMARIES[$idx]=$value ;;
    *) ;;
  esac
}

parse_config() {
  local config=$1
  local line trimmed key value current=-1 i
  [ -f "$config" ] || die "config not found: $config"
  while IFS= read -r line || [ -n "$line" ]; do
    trimmed=$(trim "$line")
    case "$trimmed" in
      ''|'#'*) continue ;;
      reports:*) continue ;;
      -*)
        current=$REPORT_COUNT
        REPORT_COUNT=$((REPORT_COUNT + 1))
        trimmed=$(trim "${trimmed#-}")
        if [ -n "$trimmed" ]; then
          key=$(trim "${trimmed%%:*}")
          value=$(trim "${trimmed#*:}")
          value=$(unquote "$value")
          set_report_field "$current" "$key" "$value"
        fi
        continue
        ;;
    esac
    key=$(trim "${trimmed%%:*}")
    value=$(trim "${trimmed#*:}")
    value=$(unquote "$value")
    case "$key" in
      title) INDEX_TITLE=$value ;;
      output) INDEX_OUTPUT=$value ;;
      name|path|url|suite|updated|summary)
        if [ "$current" -ge 0 ]; then
          set_report_field "$current" "$key" "$value"
        fi
        ;;
      *) ;;
    esac
  done < "$config"
  [ "$REPORT_COUNT" -gt 0 ] || die "no reports in $config"
  for ((i = 0; i < REPORT_COUNT; i++)); do
    [ -n "${REPORT_NAMES[$i]:-}" ] || die "report $i missing name"
    [ -n "${REPORT_PATHS[$i]:-}" ] || die "report $i missing path"
  done
}

html_escape() {
  local value=$1
  value=${value//&/&amp;}
  value=${value//</&lt;}
  value=${value//>/&gt;}
  value=${value//\"/&quot;}
  printf '%s' "$value"
}

render_index() {
  local output=$1 title=$2 dir i name path url suite updated summary href
  dir=$(dirname "$output")
  mkdir -p "$dir"
  {
    printf '<!doctype html>\n'
    printf '<html lang="en">\n<head>\n'
    printf '  <meta charset="utf-8">\n'
    printf '  <meta name="viewport" content="width=device-width, initial-scale=1">\n'
    printf '  <title>%s</title>\n' "$(html_escape "$title")"
    printf '  <style>\n'
    printf '    body { font: 16px/1.5 system-ui, sans-serif; max-width: 58rem; margin: 2rem auto; padding: 0 1rem; }\n'
    printf '    li { margin: 0 0 1rem; }\n'
    printf '    .suite { font-size: .85rem; text-transform: uppercase; color: #555; }\n'
    printf '    time { color: #555; margin-left: .5rem; }\n'
    printf '    p { margin: .25rem 0 0; color: #333; }\n'
    printf '  </style>\n'
    printf '</head>\n<body>\n'
    printf '  <h1>%s</h1>\n' "$(html_escape "$title")"
    printf '  <p>%s report(s).</p>\n' "$REPORT_COUNT"
    printf '  <ul>\n'
    for ((i = 0; i < REPORT_COUNT; i++)); do
      name=${REPORT_NAMES[$i]:-}
      path=${REPORT_PATHS[$i]:-}
      url=${REPORT_URLS[$i]:-}
      suite=${REPORT_SUITES[$i]:-}
      updated=${REPORT_UPDATED[$i]:-}
      summary=${REPORT_SUMMARIES[$i]:-}
      href=$url
      [ -n "$href" ] || href=$path
      printf '    <li><a href="%s">%s</a>' "$(html_escape "$href")" "$(html_escape "$name")"
      if [ -n "$suite" ]; then
        printf ' <span class="suite">%s</span>' "$(html_escape "$suite")"
      fi
      if [ -n "$updated" ]; then
        printf ' <time>%s</time>' "$(html_escape "$updated")"
      fi
      if [ -n "$summary" ]; then
        printf '<p>%s</p>' "$(html_escape "$summary")"
      fi
      printf '</li>\n'
    done
    printf '  </ul>\n</body>\n</html>\n'
  } > "$output"
}
