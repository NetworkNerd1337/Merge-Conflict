# Lab 04 — Hooks & Automation

## Goal

Put automation in the repo so the bad commit
from the capstone could never have landed. You
will install three hooks — pre-commit, commit-msg,
pre-push — watch each one block a real mistake,
and learn what hooks cannot do.

Work in a fresh clean `trailhead` repo:

```bash
bash tools/tangle-generator.sh --clean trailhead-04
cd trailhead-04
```

## 1. Hooks live in the repo, not on one machine

Git runs hooks from `.git/hooks` by default —
a directory that is never shared, never cloned,
and never backed up. A hook that lives only
there works on your machine and nowhere else.
This series keeps the hooks in the repo instead,
and points Git at them:

```bash
bash ../Merge-Conflict/labs/04-hooks-automation/install-hooks.sh .
```

(Adjust the path to wherever you cloned the
series repo.) The script copies three hooks into
`.githooks/` and runs `git config core.hooksPath
.githooks`. Confirm:

```bash
git config --get core.hooksPath
ls .githooks
```

Expected output:

```text
.githooks
commit-msg
pre-commit
pre-push
```

The hooks are plain shell scripts. Read them —
they are short, and knowing what they check is
the difference between "the hook blocked me"
and "the hook is broken":

- **pre-commit** — no trailing whitespace in
  staged changes, and every staged Python file
  compiles.
- **commit-msg** — the subject starts with a
  capital letter, is 10 to 72 characters, and
  does not end with a period. Merge, revert,
  fixup!, and squash! messages pass unchanged.
- **pre-push** — the tests pass before anything
  leaves the machine.

## 2. pre-commit blocks a bad commit

Try to commit a file with trailing whitespace:

```bash
printf 'tent   \n' >> trail.txt
git add trail.txt
git commit -m "Add trail file"
```

Expected output:

```text
trail.txt:1: trailing whitespace.
+tent
pre-commit: trailing whitespace in staged changes (see above).
Fix it, stage the fix, and commit again.
```

The commit did not happen — `git log` shows
nothing new, and the file is still staged. Fix
the whitespace and try again:

```bash
printf 'tent\n' > trail.txt
git add trail.txt
git commit -m "Add trail file"
```

This time it goes through. Now try to commit
code that does not compile:

```bash
printf 'def broken(:\n' > broken.py
git add broken.py
git commit -m "Add broken module"
```

Expected output:

```text
  File "broken.py", line 1
    def broken(:
               ^
SyntaxError: invalid syntax
pre-commit: broken.py does not compile.
```

Remove the file and move on:

```bash
git reset -q
rm broken.py
git status
```

(`git reset` unstages the file; the bad commit
never existed, so there is nothing else to
undo. `trail.txt` from the previous step stays —
it committed cleanly.)

## 3. commit-msg blocks a lazy message

```bash
echo "stove" >> pack-notes.txt
git add pack-notes.txt
git commit -m "wip"
```

Expected output:

```text
commit-msg: subject must start with a capital letter: wip
```

The message format is the one this repo uses:
an imperative subject, capitalised, 10 to 72
characters, no trailing period. "Add packing
notes file" passes; "wip" does not, and neither
does "fixed stuff." (lowercase) or "Add packing
notes file." (trailing period). Commit it
properly:

```bash
git commit -m "Add packing notes file"
```

## 4. pre-push blocks a broken push

This is the hook that would have caught the
capstone's bad commit. Break `remove_item` the
way the bad commit did — make it remove the
last item no matter which name you asked for:

```bash
python3 - <<'EOF'
text = open("app.py", encoding="utf-8").read()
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
open("app.py", "w", encoding="utf-8").write(text.replace(old, new))
EOF
git add app.py
git commit -m "Break remove item on purpose"
```

The commit succeeds — the hooks check messages
and whitespace and compilation, not behaviour.
That is what the tests are for, and the tests
run at push time:

```bash
git push origin main
```

Expected output:

```text
FAILED test_app.py::test_remove_item - ...
FAILED test_app.py::test_remove_missing_item - ...
2 failed, 2 passed in 0.05s
pre-push: tests failed — fix them before pushing.
error: failed to push some refs to '...'
```

Nothing left the machine. Fix it by reverting
the breaking commit — the shared-history-safe
fix Lab 06 teaches properly — and push again:

```bash
git revert --no-edit HEAD
git push origin main
```

The push goes through. If you do not have a
remote yet (Lab 00 set one up — if you skipped
that step, do it now), use a local bare repo
instead, so the push still runs the hook:

```bash
git init --bare /tmp/trailhead-remote.git
git remote add origin /tmp/trailhead-remote.git
git push origin main
```

## 5. What hooks cannot do

- **They cannot stop `--no-verify`.** Anyone
  can bypass every hook with `git commit
  --no-verify` or `git push --no-verify`. Hooks
  are a safety net for honest mistakes, not a
  security boundary. Real enforcement lives on
  the server: protected branches (Lab 05) and CI
  that runs the same checks on every push.
- **They cannot run on a machine that has not
  installed them.** Cloning the repo does not
  install the hooks — that is by design, since a
  clone that ran arbitrary code on checkout
  would be a security hole. Every new clone
  runs `install-hooks.sh` once.
- **They cannot check what they cannot see.**
  pre-commit only sees staged files; pre-push
  only runs the tests in this repo. A hook that
  takes minutes to run will be bypassed, so keep
  them fast — lint and unit tests, not the full
  suite.

The point stands anyway: the cheapest place to
catch a mistake is before the commit exists.
The capstone's bad commit passed no hook, no
test, and no review before it landed on `main`.
One of the three would have been enough.

## Troubleshooting

- **The hooks do not run at all** — check
  `git config --get core.hooksPath`. It must
  print `.githooks`. If it prints nothing, run
  `install-hooks.sh` again. If it prints
  `.githooks` and nothing still runs, check the
  files are executable: `ls -l .githooks`.
- **A hook blocks a commit you need to make
  right now** — fix the problem the hook found.
  If you are certain the hook is wrong, bypass
  it once with `--no-verify` — and then fix the
  hook, because the next person will hit the
  same wall.
- **pre-push fails but the tests pass when you
  run them by hand** — the hook runs pytest
  from the repo root with no arguments, which
  collects every `test_*.py` in the tree. A
  stray test file outside `trailhead` is the
  usual cause. Run `python3 -m pytest -q` and
  look at what it collects.
- **You want the hooks in a repo that is not
  trailhead** — copy `.githooks/` into that
  repo and run `git config core.hooksPath
  .githooks` there. The hooks are not specific
  to this app.

## Check your work

- [ ] `git config --get core.hooksPath` prints `.githooks`.
- [ ] A commit with trailing whitespace was blocked, and the same commit went through after the fix.
- [ ] A commit with uncompilable Python was blocked.
- [ ] `git commit -m "wip"` was blocked, and a proper message went through.
- [ ] A push with failing tests was blocked, and the push went through after the fix.
- [ ] You can say, for each of the three hooks, what it checks and what it cannot check.

Next: [Lab 05 — Pull Requests & Review](../05-pull-requests-review/README.md)
