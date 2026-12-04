#!/usr/bin/env bash
# break-it.sh — build a fresh tangled repo for the
# capstone. This is the mess you have to untangle.
#
# Usage: bash labs/capstone/break-it.sh [target-dir]
#
# Target defaults to ./tangled-repo. Refuses to
# overwrite an existing directory — remove it first
# if you want a fresh mess.
set -euo pipefail

cd "$(dirname "$0")/../.." || exit 1

TARGET="${1:-tangled-repo}"
if [[ -e "$TARGET" ]]; then
  echo "error: $TARGET already exists — remove it first." >&2
  exit 1
fi

bash tools/tangle-generator.sh "$TARGET"
echo
echo "Work in $TARGET. When you think it is fixed:"
echo "  bash labs/capstone/verify.sh $TARGET"
