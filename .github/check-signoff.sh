#!/bin/sh
# SPDX-License-Identifier: MIT
# Fails when a non-merge commit in BASE..HEAD has no Signed-off-by line naming its author's email.
# Fails closed: a missing argument, an unreachable commit, a git error or an empty range is a failure.
set -eu
if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
  echo "usage: check-signoff.sh BASE HEAD"
  exit 2
fi
base=$1
head=$2
if ! all=$(git rev-list "$base..$head"); then
  echo "cannot list commits in $base..$head"
  exit 1
fi
if [ -z "$all" ]; then
  echo "no commits in $base..$head"
  exit 1
fi
if ! commits=$(git rev-list --no-merges "$base..$head"); then
  echo "cannot list commits in $base..$head"
  exit 1
fi
bad=0
for c in $commits; do
  email=$(git log -1 --format=%ae "$c")
  if ! git log -1 --format=%B "$c" | grep -i '^Signed-off-by:' | grep -qiF "<$email>"; then
    echo "missing sign-off for <$email>: $(git log -1 --format='%h %s' "$c")"
    bad=1
  fi
done
if [ "$bad" -ne 0 ]; then
  echo "Sign off each commit with git commit -s (see CONTRIBUTING.md)."
  exit 1
fi
echo "every commit is signed off"
