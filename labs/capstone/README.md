# Capstone — The Repo Is a Mess

## The scenario

It is a Monday morning. You open the trailhead
repo and nothing makes sense. The tests fail on
`main`. A feature branch cannot merge. A commit
a teammate swears they made is nowhere in the
log. And there is a pull request that cannot
merge cleanly.

Four things are broken at once, and each one is
a lab you have already done. Your job: untangle
it, clean the history, land the work, and prove
the result — with evidence, not with "it looks
better now".

## 1. Break it

```bash
bash labs/capstone/break-it.sh
```

That builds a fresh tangled repo in
`tangled-repo/`. Look at it before you touch
anything:

```bash
cd tangled-repo
git log --oneline --graph --all
git status
git branch -a
```

Expected output, in shape:

```text
* aa2c112 Add export command (feature/export)
| * 9b6f0d2 Fix list ordering (main)
| * 2953d37 Add capacity limit to packing list
|/
| * 73dbe45 Add weight field to items (feature/packing-weight)
|/
* b778995 Add trailhead packing-list CLI
```

## 2. Prove it is broken

```bash
cd ..
bash labs/capstone/verify.sh tangled-repo
```

It should fail five of its eight checks, and
tell you which ones. That list is your incident:

1. **The tests fail on main** — the bad commit.
2. **`feature/packing-weight` is not merged** —
   and it cannot merge cleanly.
3. **`feature/export` is not merged.**
4. **No revert commit** — the bad commit is
   still the truth on `main`.
5. **The `--dry-run` commit is nowhere in the
   log** — it vanished.

Do not fix anything yet — diagnose first.

## 3. Diagnose

Run the diagnostics, one per problem:

```bash
cd tangled-repo
python3 -m pytest -q test_app.py
```

Two tests fail, both in `remove_item`. Read
the failing test, then read the function:

```bash
git show 9b6f0d2
```

The commit called "Fix list ordering" replaced
the name-matching removal with `items.pop()`
— it removes the last item no matter which
name you asked for. That is the bad commit.

```bash
git log --all --oneline --grep="dry-run"
```

Empty. Now the reflog:

```bash
git log -g --oneline --grep="dry-run"
```

There it is — `HEAD@{3}`. A commit on a branch
that was deleted. Lab 02 taught you where to
look.

```bash
git branch --merged main
git branch --no-merged main
```

Neither feature branch is merged. Try the
weight merge dry (do not commit anything yet):

```bash
git merge --no-commit --no-ff feature/packing-weight
git status
git merge --abort
```

It conflicts in `README.md` — the capacity
line against the weights line. The `app.py`
conflict comes later, in step 3, once the
dry-run commit is back on `main`: without it,
`main`'s side of the `add` command has nothing
for the branch's `--weight` flag to collide
with. The export branch, by contrast, touches
lines nothing else touched — it will merge
cleanly when its turn comes.

## 4. Fix it, in order

The order matters. Revert first, because the
revert is only clean while the bad commit is
still the tip of its line of work; recover the
lost commit second, because the merge after it
needs the dry-run flag in place; merge last,
because the merges are the part that needs the
other two done.

**Step 1 — Revert the bad commit.** `main` is
shared history (treat it as pushed, even
though this repo is local — the capstone is
graded on the method). Do not reset it, do not
amend it, do not rewrite it. Revert it:

```bash
git checkout main
git revert --no-edit 9b6f0d2
python3 -m pytest -q test_app.py
```

The tests pass again. The bad commit is still
in history, underneath a revert that undoes it.
That is correct — Lab 06.

**Step 2 — Recover the lost commit.** Take the
hash from the reflog, not from the log:

```bash
git log -g --format='%H %s' | grep 'dry-run'
git cherry-pick <hash>
python3 app.py add tent --dry-run
```

Expected output:

```text
Would pack tent.
```

**Step 3 — Merge the weight branch.** This is
Lab 03, for real:

```bash
git merge feature/packing-weight
```

Three hunks, two files. Resolve each by
keeping both sides: the capacity limit from
`main` and the weight field from the branch
(see Lab 03 section 1 for the exact
resolutions). Then — before you commit the
merge — run the tests:

```bash
git add app.py README.md
python3 -m pytest -q test_app.py
git commit
```

Five tests pass, including the branch's weight
test. Only then commit the merge.

**Step 4 — Merge the export branch:**

```bash
git merge feature/export
git log --oneline --graph --all
```

It merges cleanly. The graph should show both
feature branches joined into `main`.

## 5. Prove it is fixed

```bash
cd ..
bash labs/capstone/verify.sh tangled-repo
```

Expected output:

```text
PASS: no merge or rebase in progress
PASS: working tree is clean
PASS: no conflict markers in tracked files
PASS: pytest passes
PASS: feature/packing-weight is merged into main
PASS: feature/export is merged into main
PASS: bad commit reverted on main
PASS: lost --dry-run commit is on main

8 passed, 0 failed.
```

If any check fails, read what it says — each
one names the problem it found. Fix that
problem and run it again.

If you are stuck, `fix-it.sh` is the answer
key — it does the four steps above, in order.
Use it to check your work, or to reset after a
wrong turn, not as a substitute for doing the
steps. The muscle memory is the point.

```bash
bash labs/capstone/fix-it.sh tangled-repo
```

(Only on a fresh tangled repo — it refuses to
run on one that is already fixed.)

## 6. Write the incident report

Copy the template and fill it in:

```bash
cp labs/capstone/incident-report-template.md labs/capstone/incident-report.md
```

Write the summary, the timeline, the four
problems and how each was fixed, and what the
team should do differently. Paste the final
passing `verify.sh` output as evidence. The
report is the deliverable that outlives the
fix — the next person who opens this repo
should learn from it without having to repeat
it.

## Troubleshooting

- **The revert conflicts** — it should not on
  a fresh tangled repo; the bad commit is the
  tip of `main`. If you merged things first,
  the order got mixed up. Start over with a
  fresh `break-it.sh` and follow the order in
  section 4.
- **The cherry-pick says the commit is empty**
  — you already cherry-picked it, or you are
  on the wrong branch. Check `git log --oneline
  --grep="dry-run"` and `git branch
  --show-current`.
- **The weight merge has more than three
  hunks** — you may have merged before
  reverting, or cherry-picked onto the wrong
  base. The three hunks are: the `--dry-run`
  flag against `--weight`, the dry-run check
  against the weight call, and the README
  capacity line against the weights line.
- **`verify.sh` fails on "working tree is
  clean"** — you have uncommitted changes or
  untracked files in `tangled-repo`. `git status`
  shows what; commit it or remove it.
- **`verify.sh` fails on "no conflict markers"**
  — a file still has markers in it. `git grep -n
  '<<<<<<<'` finds them.

## Check your work

- [ ] `bash labs/capstone/verify.sh tangled-repo` reports 8 passed, 0 failed.
- [ ] `git log --oneline --graph --all` shows both feature branches merged into `main`, a revert commit on top of the bad commit, and the `--dry-run` commit on `main`.
- [ ] `python3 app.py add tent --weight 250`, `python3 app.py add stove --dry-run`, and `python3 app.py export` all work in `tangled-repo`.
- [ ] `python3 -m pytest -q test_app.py` reports 5 passed in `tangled-repo`.
- [ ] `labs/capstone/incident-report.md` exists, filled in, with the passing `verify.sh` output pasted in.
- [ ] You can explain, without looking, why the bad commit was reverted instead of reset, and where the lost commit was found.
