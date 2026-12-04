#!/usr/bin/env bash
# fix-it.sh — the answer key for the capstone.
#
# Usage: bash labs/capstone/fix-it.sh [repo-dir]
#
# Repo dir defaults to ./tangled-repo. Run it once,
# on a freshly generated tangled repo — it refuses to
# run on a repo that is already fixed. It does the
# four fixes the capstone teaches, in order:
#
#   1. Revert the bad commit on main (shared history
#      is never rewritten — it is fixed with a new
#      commit on top).
#   2. Recover the lost --dry-run commit from the
#      reflog with cherry-pick.
#   3. Merge feature/packing-weight and resolve its
#      conflicts by keeping both sides: the capacity
#      limit from main and the weight field from the
#      branch.
#   4. Merge feature/export (merges cleanly).
#
# Then run verify.sh on the repo: it must pass.
# If you are doing the capstone properly, do the
# steps by hand first and use this script only to
# check your work — or to reset after a wrong turn.
set -euo pipefail

REPO="${1:-tangled-repo}"
cd "$REPO" || exit 1

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "error: $REPO is not a git repository." >&2
  exit 1
fi

if git log main --format=%s | grep -q 'Revert "Fix list ordering"'; then
  echo "error: this repo looks already fixed —" >&2
  echo "run break-it.sh for a fresh tangled repo." >&2
  exit 1
fi

if [[ -z "$(git config user.name)" || -z "$(git config user.email)" ]]; then
  echo "error: set your git identity first (Lab 00):" >&2
  echo "  git config --global user.name \"Your Name\"" >&2
  echo "  git config --global user.email \"you@example.com\"" >&2
  exit 1
fi

git checkout -q main

# 1. Revert the bad commit. The grep anchors on the
# exact subject so the revert commit itself (whose
# message contains the same words) is never matched.
BAD="$(git log main --format='%H %s' \
  | grep ' Fix list ordering$' | head -1 | cut -d' ' -f1)"
git revert --no-edit "$BAD"
echo "Reverted the bad commit."

# 2. Recover the lost commit. git log -g walks the
# reflog newest-first; the original commit is the
# oldest entry with that message, so take the last.
LOST="$(git log -g --format='%H %s' \
  | grep 'dry-run' | tail -1 | cut -d' ' -f1)"
git cherry-pick "$LOST"
echo "Recovered the lost --dry-run commit."

# 3. Merge the feature branch. It conflicts in app.py
# (two hunks: the --dry-run flag from main against
# the --weight flag from the branch) and README.md
# (capacity against weights). The resolution keeps
# both sides everywhere.
if git merge feature/packing-weight \
    -m "Merge branch 'feature/packing-weight'"; then
  echo "feature/packing-weight merged cleanly."
else
  python3 - <<'PYEOF'
import sys

def resolve(path, pairs):
    text = open(path, encoding="utf-8").read()
    for old, new in pairs:
        if text.count(old) != 1:
            print(f"error: conflict block not found in {path}: {old!r}",
                  file=sys.stderr)
            sys.exit(1)
        text = text.replace(old, new)
    if "<<<<<<<" in text:
        print(f"error: markers remain in {path}", file=sys.stderr)
        sys.exit(1)
    open(path, "w", encoding="utf-8").write(text)

resolve("app.py", [
    ('    add_p.add_argument("name")\n<<<<<<< HEAD\n'
     '    add_p.add_argument("--dry-run", action="store_true")\n=======\n'
     '    add_p.add_argument("--weight", type=int, default=None)\n'
     '>>>>>>> feature/packing-weight\n',
     '    add_p.add_argument("name")\n'
     '    add_p.add_argument("--dry-run", action="store_true")\n'
     '    add_p.add_argument("--weight", type=int, default=None)\n'),
    ('    if args.command == "add":\n<<<<<<< HEAD\n'
     '        if args.dry_run:\n'
     '            print(f"Would pack {args.name}.")\n'
     '            return 0\n'
     '        return 0 if add_item(args.store, args.name) else 1\n=======\n'
     '        return 0 if add_item(args.store, args.name, args.weight) else 1\n'
     '>>>>>>> feature/packing-weight\n',
     '    if args.command == "add":\n'
     '        if args.dry_run:\n'
     '            print(f"Would pack {args.name}.")\n'
     '            return 0\n'
     '        return 0 if add_item(args.store, args.name, args.weight) else 1\n'),
])
resolve("README.md", [
    ("<<<<<<< HEAD\n"
     "Trailhead is a packing-list CLI with a 10-item capacity.\n"
     "=======\n"
     "Trailhead is a packing-list CLI with item weights.\n"
     ">>>>>>> feature/packing-weight\n",
     "Trailhead is a packing-list CLI with a 10-item capacity and item weights.\n"),
])
print("Conflicts resolved: kept both sides.")
PYEOF
  git add -A
  git commit -q -m "Merge branch 'feature/packing-weight'"
  echo "feature/packing-weight merged with conflicts resolved."
fi

# 4. Merge the clean feature branch. Its changes
# touch lines neither side of the weight merge
# touched, so this merges without a conflict.
git merge feature/export -m "Merge branch 'feature/export'"
echo "feature/export merged."

echo
echo "Done. Prove it:"
echo "  bash labs/capstone/verify.sh $REPO"
