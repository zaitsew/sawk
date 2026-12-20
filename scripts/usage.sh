#!/usr/bin/env bash
# Counters for `./check.sh usage` and `teyla products`: key=value lines read from the live Supabase project.
#
#   SAWK_PROBE_REF set, query works   usage_source=live and the counters
#   SAWK_PROBE_REF unset              usage_probe=not_configured and a reason
#   teyla missing or the query fails  usage_probe=unreachable and a reason
#
# Never zeros for a store it could not read. The ref is read-only access to a project, so it is not kept in
# this public repo: put SAWK_PROBE_REF in the untracked .env (see .env.example).
set -uo pipefail

if [ -z "${SAWK_PROBE_REF:-}" ]; then
  echo "usage_probe=not_configured"
  echo "usage_probe_reason=SAWK_PROBE_REF is not set (see .env.example)"
  exit 0
fi
if ! command -v teyla >/dev/null 2>&1; then
  echo "usage_probe=unreachable"
  echo "usage_probe_reason=the teyla CLI is not on PATH"
  exit 0
fi

out="$(teyla probe-sql "$SAWK_PROBE_REF" "select
  (select count(*) from sawk.events where starts_at > now()) as upcoming_events,
  (select count(*) from sawk.feed) as feed_items,
  (select count(*) from sawk.feedback where at > now() - interval '7 days') as feedback_7d,
  (select count(*) from sawk.runs where started_at > now() - interval '7 days' and agent <> 'ingest') as agent_runs_7d,
  (select count(distinct user_id) from sawk.feedback where at > now() - interval '7 days') as active_users_7d" 2>&1)"
rc=$?
if [ "$rc" -ne 0 ] || ! printf '%s\n' "$out" | grep -q '^upcoming_events='; then
  # One clean line: no `=`, no ref.
  reason="$(printf '%s\n' "$out" | sed -n '/[^[:space:]]/{p;q;}' | sed "s|${SAWK_PROBE_REF}|<ref>|g; s/=/:/g" | cut -c1-140)"
  echo "usage_probe=unreachable"
  echo "usage_probe_reason=${reason:-probe-sql exited $rc with no output}"
  exit 0
fi
echo "usage_source=live"
printf '%s\n' "$out"
