#!/usr/bin/env bash
# verify.sh — prove a tangled trailhead repo is fixed.
#
# Usage: bash labs/capstone/verify.sh [repo-dir]
#
# Repo dir defaults to the current directory. Exits 0
# only if all eight checks pass. Run it on a freshly
# generated tangled repo first: it must FAIL there.
# Then fix the repo by hand (or with fix-it.sh) and
# run it again: it must PASS.
set -uo pipefail

REPO="${1:-.}"
cd "$REPO" || exit 1

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "FAIL: $REPO is not a git repository."
  exit 1
fi

PASS=0
FAIL=0

check() {
  local name="$1"
  shift
  local out
  if out=$("$@" 2>&1); then
    echo "PASS: $name"
    PASS=$((PASS + 1))
  else
    echo "FAIL: $name"
    # Show the tail of whatever the check printed, so a
    # failure says why instead of just failing.
    if [[ -n "$out" ]]; then
      printf '%s\n' "$out" | sed 's/^/  /' | tail -5
    fi
    FAIL=$((FAIL + 1))
  fi
}

run_pytest() {
  if ! python3 -m pytest --version >/dev/null 2>&1; then
    echo "pytest is not installed — see Lab 00, check 10."
    return 1
  fi
  PYTHONDONTWRITEBYTECODE=1 \
    python3 -m pytest -q -p no:cacheprovider test_app.py
}

GIT_DIR="$(git rev-parse --git-dir)"

# 1. No merge or rebase left half-finished.
check "no merge or rebase in progress" bash -c "
  test ! -e \"$GIT_DIR/MERGE_HEAD\" &&
  test ! -d \"$GIT_DIR/rebase-merge\" &&
  test ! -d \"$GIT_DIR/rebase-apply\""

# 2. Nothing uncommitted, nothing untracked.
check "working tree is clean" bash -c \
  'test -z "$(git status --porcelain)"'

# 3. No conflict markers left in any tracked file.
check "no conflict markers in tracked files" bash -c \
  '! git grep -q "<<<<<<<" -- .'

# 4. The tests pass — the bad commit is really gone,
# not just reverted on paper.
check "pytest passes" run_pytest

# 5. The feature branch that could not merge is merged.
check "feature/packing-weight is merged into main" bash -c \
  "git branch --merged main | grep -q 'feature/packing-weight'"

# 6. The clean feature branch is merged too.
check "feature/export is merged into main" bash -c \
  "git branch --merged main | grep -q 'feature/export'"

# 7. The bad commit was reverted, not rewritten away:
# main is shared history, so the fix must be a new
# commit on top, not a rewrite of the past.
check "bad commit reverted on main" bash -c \
  "git log main --format=%s | grep -q 'Revert \"Fix list ordering\"'"

# 8. The lost commit came back from the reflog.
check "lost --dry-run commit is on main" bash -c \
  "git log main --format=%s | grep -q 'dry-run'"

echo
echo "$PASS passed, $FAIL failed."
test "$FAIL" = "0"
