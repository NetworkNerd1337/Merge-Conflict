#!/usr/bin/env bash
# install-hooks.sh — install the Lab 04 hooks into a
# repo and point git at them.
#
# Usage: bash labs/04-hooks-automation/install-hooks.sh [repo-dir]
#
# Repo dir defaults to the current directory. The
# hooks are copied into <repo>/.githooks and git is
# told to look there (core.hooksPath), instead of
# the default .git/hooks — because .git is not
# shared, and a hook that lives only on one machine
# is a hook the next clone does not have.
set -euo pipefail

REPO="${1:-.}"
SRC="$(cd "$(dirname "$0")" && pwd)/hooks"

cd "$REPO" || exit 1
git rev-parse --git-dir >/dev/null

mkdir -p .githooks
cp "$SRC/pre-commit" "$SRC/commit-msg" "$SRC/pre-push" .githooks/
chmod +x .githooks/pre-commit .githooks/commit-msg .githooks/pre-push
git config core.hooksPath .githooks

echo "Hooks installed in $REPO/.githooks and core.hooksPath set."
echo "Try to break them: make a bad commit and watch it get refused."
