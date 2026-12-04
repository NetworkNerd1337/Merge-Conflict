#!/usr/bin/env bash
# tangle-generator.sh — build the trailhead repo the labs
# work against: a small, real Python CLI with a
# deliberately tangled history.
#
# Usage:
#   bash tools/tangle-generator.sh [--clean] [target-dir]
#
# Default target is ./trailhead-tangled. With --clean
# the target is ./trailhead and the repo has just the
# one starter commit — the clean starting point Lab 00
# and Lab 01 use. Without --clean the repo has:
#
#   - main: starter -> capacity commit -> bad commit
#     ("Fix list ordering", which breaks remove_item
#     and makes two tests fail)
#   - feature/packing-weight: diverged from the
#     starter, adds a weight field; merging it into
#     main conflicts in app.py and README.md
#   - feature/export: diverged from the starter, adds
#     an export command; merges cleanly
#   - a lost commit ("Add --dry-run flag") made on a
#     deleted branch: not in any branch, recoverable
#     from the reflog
#
# Deterministic: every commit uses a fixed author,
# committer, and timestamp, so running the generator
# twice produces the same history (same hashes).
# The fixed identity is only used for the
# generator's own commits — it is removed from the
# repo config at the end, so the learner's own git
# identity applies to their commits.
set -euo pipefail

CLEAN=0
if [[ "${1:-}" == "--clean" ]]; then
  CLEAN=1
  shift
fi

TARGET="${1:-trailhead-tangled}"
if [[ "$CLEAN" == "1" && "$TARGET" == "trailhead-tangled" ]]; then
  TARGET="trailhead"
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STARTER="$ROOT/starter"

if [[ -e "$TARGET" ]]; then
  echo "error: $TARGET already exists — remove it first." >&2
  exit 1
fi

export GIT_AUTHOR_NAME="Alex Learner"
export GIT_AUTHOR_EMAIL="alex@example.com"
export GIT_COMMITTER_NAME="Alex Learner"
export GIT_COMMITTER_EMAIL="alex@example.com"

commit_as() {
  # commit_as <iso-date> <message>
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" \
    git commit -q -m "$2"
}

apply_patch() {
  # apply_patch <file> <patch-file>
  python3 "$2" "$1"
}

mkdir -p "$TARGET"
cd "$TARGET"
git init -q -b main
git config user.name "Alex Learner"
git config user.email "alex@example.com"

cp "$STARTER/app.py" "$STARTER/test_app.py" "$STARTER/README.md" .
cp "$STARTER/.gitignore" .
git add -A
commit_as "2026-11-02T09:00:00+00:00" "Add trailhead packing-list CLI"
INITIAL="$(git rev-parse HEAD)"

if [[ "$CLEAN" == "1" ]]; then
  git config --unset user.name
  git config --unset user.email
  echo "Clean starter repo created in $TARGET."
  git log --oneline
  exit 0
fi

# --- feature/packing-weight, diverged from the starter ---
git checkout -q -b feature/packing-weight "$INITIAL"
cat > /tmp/mc-weight.py <<'PYEOF'
import sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
def replace(old, new):
    global text
    if text.count(old) != 1:
        print(f"error: expected exactly 1 match in {path} for: {old!r}", file=sys.stderr)
        sys.exit(1)
    text = text.replace(old, new)
replace("def add_item(store, name):",
        "def add_item(store, name, weight=None):")
replace('    items.append({"name": name})',
        '    item = {"name": name}\n'
        '    if weight is not None:\n'
        '        item["weight"] = weight\n'
        '    items.append(item)')
replace('    for item in items:\n        print(item["name"])',
        '    for item in items:\n'
        '        if "weight" in item:\n'
        '            print(f"{item[\'name\']} ({item[\'weight\']}g)")\n'
        '        else:\n'
        '            print(item["name"])')
replace('    add_p.add_argument("name")',
        '    add_p.add_argument("name")\n'
        '    add_p.add_argument("--weight", type=int, default=None)')
replace("        return 0 if add_item(args.store, args.name) else 1",
        "        return 0 if add_item(args.store, args.name, args.weight) else 1")
open(path, "w", encoding="utf-8").write(text)
PYEOF
apply_patch app.py /tmp/mc-weight.py
cat >> test_app.py <<'EOF'


def test_add_with_weight(tmp_path):
    store = str(tmp_path / "pack.json")
    assert add_item(store, "tent", weight=250) is True
    assert list_items(store)[0]["weight"] == 250
EOF
python3 - <<'PYEOF'
path = "README.md"
text = open(path, encoding="utf-8").read()
old = "Trailhead is a packing-list CLI."
assert text.count(old) == 1
open(path, "w", encoding="utf-8").write(
    text.replace(old, "Trailhead is a packing-list CLI with item weights."))
PYEOF
git add -A
commit_as "2026-11-02T10:00:00+00:00" "Add weight field to items"

# --- main: capacity commit, then the bad commit ---
git checkout -q main
cat > /tmp/mc-capacity.py <<'PYEOF'
import sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
def replace(old, new):
    global text
    if text.count(old) != 1:
        print(f"error: expected exactly 1 match in {path} for: {old!r}", file=sys.stderr)
        sys.exit(1)
    text = text.replace(old, new)
replace('    items = load_items(store)\n'
        '    if name in [i["name"] for i in items]:',
        '    items = load_items(store)\n'
        '    if len(items) >= CAPACITY:\n'
        '        print("Pack is full.")\n'
        '        return False\n'
        '    if name in [i["name"] for i in items]:')
open(path, "w", encoding="utf-8").write(text)
PYEOF
apply_patch app.py /tmp/mc-capacity.py
python3 - <<'PYEOF'
path = "README.md"
text = open(path, encoding="utf-8").read()
old = "Trailhead is a packing-list CLI."
assert text.count(old) == 1
open(path, "w", encoding="utf-8").write(
    text.replace(old, "Trailhead is a packing-list CLI with a 10-item capacity."))
PYEOF
git add -A
commit_as "2026-11-02T11:00:00+00:00" "Add capacity limit to packing list"

cat > /tmp/mc-bad.py <<'PYEOF'
import sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
old = '''def remove_item(store, name):
    items = load_items(store)
    for item in items:
        if item["name"] == name:
            items.remove(item)
            save_items(store, items)
            print(f"Removed {name}.")
            return True
    print(f"{name} is not in the pack.")
    return False
'''
new = '''def remove_item(store, name):
    items = load_items(store)
    if not items:
        print(f"{name} is not in the pack.")
        return False
    items.pop()
    save_items(store, items)
    print(f"Removed {name}.")
    return True
'''
assert text.count(old) == 1
open(path, "w", encoding="utf-8").write(text.replace(old, new))
PYEOF
apply_patch app.py /tmp/mc-bad.py
git add -A
commit_as "2026-11-02T12:00:00+00:00" "Fix list ordering"

# --- feature/export, diverged from the starter ---
git checkout -q -b feature/export "$INITIAL"
cat > /tmp/mc-export.py <<'PYEOF'
import sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
def replace(old, new):
    global text
    if text.count(old) != 1:
        print(f"error: expected exactly 1 match in {path} for: {old!r}", file=sys.stderr)
        sys.exit(1)
    text = text.replace(old, new)
replace("def main(argv=None):",
        'def export_items(store):\n'
        '    print(json.dumps(load_items(store), indent=2))\n'
        '\n'
        '\n'
        'def main(argv=None):')
replace('    remove_p.add_argument("name")',
        '    remove_p.add_argument("name")\n'
        '    sub.add_parser("export", help="print the pack as JSON")')
replace('    if args.command == "remove":\n'
        '        return 0 if remove_item(args.store, args.name) else 1\n'
        '    list_items(args.store)',
        '    if args.command == "remove":\n'
        '        return 0 if remove_item(args.store, args.name) else 1\n'
        '    if args.command == "export":\n'
        '        export_items(args.store)\n'
        '        return 0\n'
        '    list_items(args.store)')
open(path, "w", encoding="utf-8").write(text)
PYEOF
apply_patch app.py /tmp/mc-export.py
git add -A
commit_as "2026-11-02T13:00:00+00:00" "Add export command"

# --- the lost commit: made on a branch, then deleted ---
git checkout -q -b wip/dry-run main
cat > /tmp/mc-dryrun.py <<'PYEOF'
import sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
def replace(old, new):
    global text
    if text.count(old) != 1:
        print(f"error: expected exactly 1 match in {path} for: {old!r}", file=sys.stderr)
        sys.exit(1)
    text = text.replace(old, new)
replace('    add_p.add_argument("name")',
        '    add_p.add_argument("name")\n'
        '    add_p.add_argument("--dry-run", action="store_true")')
replace('    if args.command == "add":\n'
        '        return 0 if add_item(args.store, args.name) else 1',
        '    if args.command == "add":\n'
        '        if args.dry_run:\n'
        '            print(f"Would pack {args.name}.")\n'
        '            return 0\n'
        '        return 0 if add_item(args.store, args.name) else 1')
open(path, "w", encoding="utf-8").write(text)
PYEOF
apply_patch app.py /tmp/mc-dryrun.py
git add -A
commit_as "2026-11-02T14:00:00+00:00" "Add --dry-run flag to add command"
git checkout -q main
git branch -q -D wip/dry-run

# The learner's own identity applies from here on.
git config --unset user.name
git config --unset user.email

echo "Tangled repo created in $TARGET."
echo
git log --oneline --graph --all
echo
echo "Branches: $(git branch --format='%(refname:short)' | tr '\n' ' ')"
echo "The --dry-run commit is gone from every branch —"
echo "find it in the reflog: git log -g --oneline --grep=dry-run"
