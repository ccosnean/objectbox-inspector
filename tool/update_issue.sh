#!/usr/bin/env bash
# Opens, updates or closes the one ObjectBox upgrade issue of this repository
# to match <results>/report.json. Needs GH_TOKEN and GH_REPO.
set -euo pipefail

report="$1/report.json"
label="objectbox-upgrade"

body="$(mktemp)"
trap 'rm -f "${body:?}"' EXIT
jq -r .body "$report" >"$body"
title="$(jq -r .title "$report")"

issue="$(gh issue list --label "$label" --state open --limit 1 --json number,title)"
number="$(jq -r '.[0].number // empty' <<<"$issue")"
old_title="$(jq -r '.[0].title // empty' <<<"$issue")"

if [ "$(jq -r .needsAttention "$report")" != "true" ]; then
  if [ -n "$number" ]; then
    gh issue close "$number" --comment \
      "All tests pass with the latest ObjectBox versions, nothing is left to do."
  fi
  echo "Nothing to do."
elif [ -z "$number" ]; then
  gh label create "$label" --color 1D76DB --force \
    --description "A new ObjectBox version needs changes in this repository"
  gh issue create --title "$title" --label "$label" --body-file "$body"
else
  gh issue edit "$number" --title "$title" --body-file "$body"
  # Edits do not notify anyone, so announce a new version with a comment.
  if [ "$title" != "$old_title" ]; then
    gh issue comment "$number" --body "This is now about: $title"
  fi
fi
