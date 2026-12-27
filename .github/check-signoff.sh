#!/bin/sh
# SPDX-License-Identifier: MIT
# Fails when a non-merge commit in BASE..HEAD has no Signed-off-by line naming its author's email.
set -eu
base=$1
head=$2
bad=0
for c in $(git rev-list --no-merges "$base..$head"); do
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
