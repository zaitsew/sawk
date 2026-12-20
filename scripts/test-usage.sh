#!/usr/bin/env bash
# Tests the three branches of scripts/usage.sh with a stand-in `teyla` on PATH. No network, no project.
#
#   bash scripts/test-usage.sh
set -uo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
fail=0
check() { # name, haystack, needle
  if printf '%s\n' "$2" | grep -qF -- "$3"; then echo "ok   $1"; else echo "FAIL $1: wanted '$3' in:"; printf '%s\n' "$2" | sed 's/^/       /'; fail=1; fi
}
absent() { # name, haystack, needle
  if printf '%s\n' "$2" | grep -qF -- "$3"; then echo "FAIL $1: found '$3' in:"; printf '%s\n' "$2" | sed 's/^/       /'; fail=1; else echo "ok   $1"; fi
}

mkdir -p "$tmp/live" "$tmp/broken" "$tmp/empty"
cat > "$tmp/live/teyla" <<'STUB'
#!/bin/sh
printf 'upcoming_events=7\nfeed_items=3\nfeedback_7d=0\nagent_runs_7d=1\nactive_users_7d=0\n'
STUB
cat > "$tmp/broken/teyla" <<'STUB'
#!/bin/sh
echo "probe-sql failed for project secretref123: connection refused" >&2
exit 3
STUB
chmod +x "$tmp/live/teyla" "$tmp/broken/teyla"
# A PATH with the basics but no teyla.
for b in bash sh sed grep cut printf; do p="$(command -v "$b")"; [ -n "$p" ] && ln -sf "$p" "$tmp/empty/$b"; done

# 1. live: the counters, and the source
out="$(PATH="$tmp/live:$PATH" SAWK_PROBE_REF=secretref123 scripts/usage.sh)"
check "live: source"   "$out" "usage_source=live"
check "live: counters" "$out" "upcoming_events=7"
absent "live: not unreachable" "$out" "unreachable"

# 2. not configured: says so, no counters
out="$(PATH="$tmp/live:$PATH" SAWK_PROBE_REF= scripts/usage.sh)"
check "unset: not_configured" "$out" "usage_probe=not_configured"
absent "unset: no counters" "$out" "feed_items"

# 3. unreachable: the query fails, and the ref is not printed
out="$(PATH="$tmp/broken:$PATH" SAWK_PROBE_REF=secretref123 scripts/usage.sh)"
check "failing: unreachable" "$out" "usage_probe=unreachable"
check "failing: reason" "$out" "usage_probe_reason=probe-sql failed for project <ref>: connection refused"
absent "failing: no ref" "$out" "secretref123"
absent "failing: no zeros" "$out" "feed_items=0"

# 3b. unreachable: no teyla at all
out="$(PATH="$tmp/empty" SAWK_PROBE_REF=secretref123 /bin/bash scripts/usage.sh)"
check "no teyla: unreachable" "$out" "usage_probe=unreachable"
check "no teyla: reason" "$out" "teyla CLI is not on PATH"

exit "$fail"
