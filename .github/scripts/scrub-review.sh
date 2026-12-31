#!/usr/bin/env bash
# Deletes the review output files when one of them has a credential pattern, or
# when the comments file is not valid JSON. The scan covers the raw text and the
# decoded JSON strings. publish-review.sh then posts its "did not complete" stub
# and fails the job.
set -euo pipefail

PATTERN='sk-ant-[A-Za-z0-9_-]{10,}|gh[pour]_[A-Za-z0-9]{20,}|ghs_[A-Za-z0-9._-]{20,}|github_pat_[A-Za-z0-9_]{20,}'
SUMMARY=/tmp/summary-block.md
COMMENTS=/tmp/review-comments.json

discard() {
  echo "::error::$1 Discarding the review output."
  rm -f "$SUMMARY" "$COMMENTS"
  exit 0
}

for f in "$SUMMARY" "$COMMENTS"; do
  if [ -f "$f" ] && grep -Eq "$PATTERN" "$f"; then
    discard "Review output contains a credential pattern."
  fi
done

if [ -s "$COMMENTS" ]; then
  DECODED="$(jq -r '.. | strings, (objects | keys[])' "$COMMENTS" 2> /dev/null)" ||
    discard "The review comments are not valid JSON."
  if grep -Eq "$PATTERN" <<< "$DECODED"; then
    discard "Review output contains a credential pattern."
  fi
fi
