#!/bin/bash
# ollama-usage.sh — real spend on Ollama Cloud from the official API.
# No estimates and no local price table: the provider is the only source.
#
#   ollama-usage.sh report        # balance + today + 7d, one line
#   ollama-usage.sh balance       # remaining credits
#   ollama-usage.sh 24h|7d|30d    # usage window, per model
#   ... --json                    # machine-readable
#
# Key: OLLAMA_API_KEY from the environment, or a line OLLAMA_API_KEY=...
# in OLLAMA_KEY_FILE (default /etc/litellm/env). The key is never printed
# and never passed in argv (it goes to curl through --config -).
set -euo pipefail

RANGE="${1:-24h}"
MODE="${2:-}"
KEY_FILE="${OLLAMA_KEY_FILE:-/etc/litellm/env}"
TZNAME="${USAGE_TZ:-Europe/Prague}"

case "$RANGE" in
  balance) URL="https://ollama.com/api/balance" ;;
  24h|7d|30d) URL="https://ollama.com/api/usage?range=${RANGE}&group_by=model" ;;
  report) URL="" ;;
  *) echo "usage: $0 [24h|7d|30d|balance|report] [--json]" >&2; exit 2 ;;
esac

if [ -n "${OLLAMA_API_KEY:-}" ]; then
  KEY="$OLLAMA_API_KEY"
elif [ -r "$KEY_FILE" ]; then
  KEY=$(grep -oP '(?<=^OLLAMA_API_KEY=).*' "$KEY_FILE" || true)
else
  echo "ollama-usage: no key: set OLLAMA_API_KEY or make $KEY_FILE readable" >&2
  exit 2
fi
[ -n "${KEY:-}" ] || { echo "ollama-usage: empty key" >&2; exit 2; }

fetch() {
  local body
  if ! body=$(printf 'header = "Authorization: Bearer %s"\n' "$KEY" | curl -sS --fail --show-error --config - --max-time 20 "$1"); then
    echo "ollama-usage: request failed: $1 (network error or HTTP error status)" >&2
    return 4
  fi
  printf '%s' "$body"
}

if [ "$RANGE" = "report" ]; then
  BAL=$(fetch "https://ollama.com/api/balance") || exit 4
  WEEK=$(fetch "https://ollama.com/api/usage?range=7d&group_by=model") || exit 4
  DAY=$(fetch "https://ollama.com/api/usage?range=24h&group_by=model") || exit 4
  unset KEY
  # "today" starts at local midnight; the API buckets by UTC hour, so the
  # boundary is converted to UTC before comparing bucket timestamps.
  MID_EPOCH=$(TZ="$TZNAME" date -d "today 00:00" +%s)
  MID=$(date -u -d "@$MID_EPOCH" +%Y-%m-%dT%H:%M:%SZ)
  MEASURED=$(TZ="$TZNAME" date '+%Y-%m-%d %H:%M:%S %Z (%:z)')
  MEASURED_UTC=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  # Each response is validated on its own: a valid 24h payload must not make a
  # broken 7d or balance payload look acceptable.
  jq -e '.included.balance_usd != null' >/dev/null 2>&1 <<<"$BAL" || {
    echo "ollama-usage: invalid balance response: missing included.balance_usd" >&2; exit 3; }
  jq -e '.totals.usage_usd != null' >/dev/null 2>&1 <<<"$WEEK" || {
    echo "ollama-usage: invalid 7d usage response: missing totals.usage_usd" >&2; exit 3; }
  jq -e '.buckets != null' >/dev/null 2>&1 <<<"$DAY" || {
    echo "ollama-usage: invalid 24h usage response: missing buckets" >&2; exit 3; }
  if [ "$MODE" = "--json" ]; then
    jq -cn --argjson bal "$BAL" --argjson wk "$WEEK" --argjson dy "$DAY" \
           --arg mid "$MID" --arg at "$MEASURED" --arg atutc "$MEASURED_UTC" \
           --arg tz "$TZNAME" '
      {
        balance_usd: $bal.included.balance_usd,
        allowance_usd: $bal.included.allowance_usd,
        today_usd: ([$dy.buckets[]? | select(.from >= $mid) | .usage_usd] | add // 0),
        today_requests: ([$dy.buckets[]? | select(.from >= $mid) | .request_count] | add // 0),
        week_usd: $wk.totals.usage_usd,
        week_avg_usd: (($wk.totals.usage_usd // 0) / 7),
        week_max_usd: ([$wk.buckets[]? | .usage_usd // 0] | max // 0),
        measured_at: $at,
        measured_at_utc: $atutc,
        timezone: $tz,
        today_from_utc: $mid
      }'
    exit 0
  fi
  jq -rn --argjson bal "$BAL" --argjson wk "$WEEK" --argjson dy "$DAY" \
         --arg mid "$MID" --arg at "$MEASURED" '
    ([$dy.buckets[]? | select(.from >= $mid) | .usage_usd] | add // 0) as $today
    | ([$dy.buckets[]? | select(.from >= $mid) | .request_count] | add // 0) as $req
    | ([$wk.buckets[]? | .usage_usd // 0] | max // 0) as $max
    | "balance \(($bal.included.balance_usd * 10000 | round) / 10000) USD"
      + " | today \(($today * 10000 | round) / 10000) USD (\($req) req)"
      + " | 7d \(($wk.totals.usage_usd * 10000 | round) / 10000) USD"
      + " (avg \((($wk.totals.usage_usd // 0) / 7 * 10000 | round) / 10000)/day, max \(($max * 10000 | round) / 10000))"
      + " | measured \($at)"'
  exit 0
fi

RESP=$(fetch "$URL") || exit 4
unset KEY

case "$RESP" in
  \{*) ;;
  *) echo "ollama-usage: unexpected response: ${RESP:0:200}" >&2; exit 3 ;;
esac

if [ "$MODE" = "--json" ]; then
  printf '%s\n' "$RESP"
  exit 0
fi

if [ "$RANGE" = "balance" ]; then
  printf '%s' "$RESP" | jq .
  exit 0
fi

printf '%s' "$RESP" | jq -r '
  .totals as $t
  | "range=\(.range)  requests=\($t.request_count)  usage_usd=\($t.usage_usd)  in=\($t.input_tokens)  cached=\($t.cached_input_tokens)  out=\($t.output_tokens)",
    "",
    "model\trequests\tusage_usd",
    ($t.groups[]? | "\(.model)\t\(.request_count)\t\(.usage_usd)")
' | if command -v column >/dev/null; then column -t -s $'\t'; else cat; fi
