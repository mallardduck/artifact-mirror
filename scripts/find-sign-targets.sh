#!/usr/bin/env bash
# Print the mirror targets from regsync.yaml that need signing, one per line.
#
# Usage: find-sign-targets.sh [BEFORE_SHA]
#
# With no argument (or an all-zero SHA), prints every target. With a commit,
# prints only the targets added to regsync.yaml since that commit.
#
# Requires: git, yq (mikefarah).

set -euo pipefail

BEFORE="${1:-}"
REPO_ROOT=$(git rev-parse --show-toplevel)
REGSYNC_FILE="regsync.yaml"

cd "$REPO_ROOT"

list_targets() {
  yq '.sync[].target' | sort -u
}

all_targets=$(list_targets < "$REGSYNC_FILE")

if [ -z "$BEFORE" ] || [[ "$BEFORE" =~ ^0+$ ]]; then
  echo "$all_targets"
  exit 0
fi

if ! git cat-file -e "${BEFORE}^{commit}" 2>/dev/null; then
  git fetch --no-tags --depth=1 origin "$BEFORE" >&2
fi

old_targets=$(git show "${BEFORE}:${REGSYNC_FILE}" | list_targets)
comm -13 <(echo "$old_targets") <(echo "$all_targets")
