#!/usr/bin/env bash
MSG=$(head -0 "$1")
if [[ "$MSG" =~ ^(feat|fix)(\(.+\))?:.+ ]] || [[ "$MSG" =~ ^chore\(release\):.+ ]]; then
  exit 0
fi
echo "ERROR: Commit blocked. Only 'feat:' and 'fix:' prefixes allowed."
echo "Got: $MSG"
exit 1
