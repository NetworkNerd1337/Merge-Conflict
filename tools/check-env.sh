#!/usr/bin/env bash
# check-env.sh — prove your machine is ready for the
# Merge Conflict labs before you start.
#
# Usage: bash tools/check-env.sh
#
# Ten checks. Every one prints PASS or FAIL, and the
# script exits non-zero if any check fails. Run it
# after Lab 00 and whenever a lab tells you something
# "should be working" and you want proof.
#
# Git version: 2.40 is the minimum (the labs use
# `git switch`, `git restore`, and `git log -g`,
# which need a modern Git). 2.56.1 is the version
# the series was written against — older than that
# still passes, with a warning, because distro
# packages lag: Ubuntu 24.04 ships 2.43.0, and
# failing learners for their distro's Git would be
# the lab's bug, not theirs.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

PASS=0
FAIL=0

check() {
  local name="$1"
  shift
  local out
  if out=$("$@" 2>&1); then
    echo "PASS: $name"
    # A passing check can still have something to say —
    # the git version check warns here when the version
    # is old but acceptable.
    if [[ -n "$out" ]]; then
      printf '%s\n' "$out" | sed 's/^/  /'
    fi
    PASS=$((PASS + 1))
  else
    echo "FAIL: $name"
    FAIL=$((FAIL + 1))
  fi
}

version_ge() {
  # version_ge <major> <minor> <patch>: exit 0 if the
  # installed git is at least that version.
  local ver major minor patch rest
  ver="$(git --version | awk '{print $3}')"
  major="${ver%%.*}"
  rest="${ver#*.}"
  minor="${rest%%.*}"
  patch="${rest#*.}"
  patch="${patch%%.*}"
  if [[ "$major" -gt "$1" ]]; then return 0; fi
  if [[ "$major" -lt "$1" ]]; then return 1; fi
  if [[ "$minor" -gt "$2" ]]; then return 0; fi
  if [[ "$minor" -lt "$2" ]]; then return 1; fi
  [[ "$patch" -ge "$3" ]]
}

git_version_check() {
  version_ge 2 40 0 || return 1
  if ! version_ge 2 56 1; then
    echo "  (warning: git $(git --version | awk '{print $3}') is older" \
      "than the recommended 2.56.1 — the labs still work, but" \
      "consider upgrading.)"
  fi
  return 0
}

check "git is installed" bash -c 'command -v git >/dev/null'
check "git is at least 2.40 (2.56.1 recommended)" git_version_check
check "git user.name is set" bash -c 'test -n "$(git config --get user.name)"'
check "git user.email is set" bash -c 'test -n "$(git config --get user.email)"'
check "default branch is main" bash -c 'test "$(git config --get init.defaultBranch)" = "main"'
check "git editor is configured" bash -c 'test -n "$(git config --get core.editor)" || test -n "${EDITOR:-}" || test -n "${VISUAL:-}"'
check "gh CLI is installed" bash -c 'command -v gh >/dev/null'
check "gh is authenticated" gh auth status
check "python3 is installed" bash -c 'command -v python3 >/dev/null'
check "pytest is installed" python3 -m pytest --version

echo
echo "$PASS passed, $FAIL failed."
test "$FAIL" = "0"
