# Lab 03 — Merge Conflicts, Deep Dive

## Goal

This is the namesake lab: every kind of conflict
Git can produce, resolved for real — content
conflicts in the same lines, delete/modify and
rename conflicts, the same file edited on both
sides in different ways. You will use
`git mergetool`, use `--ours` and `--theirs`
deliberately instead of blindly, and prove every
merge with the tests before you commit it.

The rule for this lab, and for every merge after
it: **resolve, test, then commit the merge.**
A merge commit is a promise that the result
works. Run the tests before you make it.

## 1. A content conflict, resolved by hand

Generate a fresh tangled repo — the one whose
branches genuinely diverge:

```bash
bash tools/tangle-generator.sh tangled-03
cd tangled-03
git log --oneline --graph --all
```

```text
* aa2c112 Add export command (feature/export)
| * 9b6f0d2 Fix list ordering (main)
| * 2953d37 Add capacity limit to packing list
|/
| * 73dbe45 Add weight field to items (feature/packing-weight)
|/
* b778995 Add trailhead packing-list CLI
```

First, a baseline. Run the tests on `main`
before you merge anything:

```bash
python3 -m pytest -q test_app.py
```

Expected output:

```text
2 failed, 2 passed in 0.05s
```

Two tests fail — the bad commit ("Fix list
ordering") is already on `main`. Remember that
number: after your merge, the same two tests
should still be the only ones failing. If a new
test fails, the merge broke it; if the same two
fail, the merge is clean and the failures belong
to `main`, not to you.

Next, recover the lost commit. Lab 02 taught
you where it is — the reflog, not the log:

```bash
git log -g --format='%H %s' | grep 'dry-run'
git cherry-pick <hash>
python3 app.py add tent --dry-run
```

Expected output:

```text
Would pack tent.
```

(The hash is the one from your reflog, not the
one printed here.) The flag belongs on `main`
before the merge, because the merge is about
`main`'s work meeting the branch's work — and
the dry-run flag is part of `main`'s work.

Now merge the weight branch into `main`:

```bash
git merge feature/packing-weight
```

Expected output:

```text
Auto-merging README.md
CONFLICT (content): Merge conflict in README.md
Auto-merging app.py
CONFLICT (content): Merge conflict in app.py
Automatic merge failed; fix conflicts and then commit the result.
```

Two files, three conflict hunks. Look at each
one before touching anything:

```bash
git status
git diff --check
```

`git diff --check` lists the conflict markers
Git sees — it is the fastest way to confirm
what is still unresolved.

**README.md** — one hunk. `main` says the CLI
has a 10-item capacity; the branch says it has
item weights. Both are true, so the resolution
keeps both:

```text
Trailhead is a packing-list CLI with a 10-item capacity and item weights.
```

**app.py, first hunk** — the `add` parser.
`main` added `--dry-run` after the `name`
argument; the branch added `--weight` in the
same spot. Keep both, one per line:

```python
    add_p.add_argument("name")
    add_p.add_argument("--dry-run", action="store_true")
    add_p.add_argument("--weight", type=int, default=None)
```

**app.py, second hunk** — the `add` command
branch. `main` checks `args.dry_run` first and
then calls `add_item` without a weight; the
branch calls `add_item` with a weight and has no
dry-run check. Keep both — the dry-run check
first, then the call with the weight:

```python
    if args.command == "add":
        if args.dry_run:
            print(f"Would pack {args.name}.")
            return 0
        return 0 if add_item(args.store, args.name, args.weight) else 1
```

Notice what did not conflict: `add_item`
itself. `main` added the capacity check at the
top of the function and the branch added the
weight parameter — different lines, so Git
merged them on its own. The merged function has
both. Check that is true before you commit:

```bash
grep -n "CAPACITY\|weight" app.py | head
```

Now the rule: **test before you commit the
merge.**

```bash
git add app.py README.md
python3 -m pytest -q test_app.py
```

Expected output:

```text
2 failed, 3 passed in 0.05s
```

Five tests now, not four — the merge brought
in the branch's weight test, and it passes.
The two failures are the same two from the
baseline: the bad commit, still on `main`,
still failing exactly the same way. The merge
introduced no new failure. That comparison —
baseline before, same failures after — is how
you prove a merge is correct when the repo you
are merging into is already broken. The
capstone reverts the bad commit; this lab is
about the merge, so leave it in place.

Only now commit:

```bash
git commit
```

Keep the merge message Git filled in. Then
merge the clean branch, which needs no
resolution at all:

```bash
git merge feature/export
git log --oneline --graph --all
python3 app.py add tent --weight 250
python3 app.py list
python3 app.py export
```

Expected output:

```text
Packed tent.
tent (250g)
[
  {
    "name": "tent",
    "weight": 250
  }
]
```

The weight flag, the dry-run flag, the capacity
limit, and the export command all work in one
repo. That is what a resolved merge is for.

## 2. Delete/modify: one side deleted the file

A content conflict is two edits. A delete/modify
conflict is one side deleting a file the other
side edited — Git cannot know whether the file
should exist. Work in a scratch repo. The file
has to exist on both sides before one side can
delete it, so commit it first:

```bash
cd ..
bash tools/tangle-generator.sh --clean scratch-dm
cd scratch-dm
printf 'trip notes\n' > NOTES.md
git add NOTES.md
git commit -m "Add trip notes file"
git switch -c feature/drop-notes
git rm NOTES.md
git commit -m "Remove trip notes file"
git switch main
printf 'food notes\n' >> NOTES.md
git add NOTES.md
git commit -m "Add food notes"
git merge feature/drop-notes
```

Expected output:

```text
CONFLICT (modify/delete): NOTES.md deleted in feature/drop-notes and modified in HEAD.
Automatic merge failed; fix conflicts and then commit the result.
```

`git status` offers the two resolutions
explicitly:

```bash
git status
```

```text
Unmerged paths:
  (use "git add <file>..." to mark resolution)
  (use "git rm <file>..." to mark resolution)

	deleted by them:   NOTES.md
```

- The file should be gone: `git rm NOTES.md`,
  then commit the merge.
- The file should stay, with `main`'s edits:
  `git checkout --ours -- NOTES.md`, then
  `git add NOTES.md`, then commit the merge.

Here the notes are still wanted, so keep them:

```bash
git checkout --ours -- NOTES.md
git add NOTES.md
git commit -m "Merge branch 'feature/drop-notes'"
cat NOTES.md
```

`--ours` means "the side I am on" (`main`, here)
and `--theirs` means "the side I am merging"
(the branch). Which one is which depends on
which direction you merge — during a rebase
they swap, which is one more reason to say the
branch name out loud before you type either
flag. Lab 06 comes back to this.

## 3. Rename conflicts

One side renames a file, the other side renames
it differently. Git tracks content, not names,
so it knows both new files are the same file —
and it cannot pick a name for you. Work in a
fresh scratch repo:

```bash
cd ..
bash tools/tangle-generator.sh --clean scratch-rn
cd scratch-rn
printf 'trip notes\n' > NOTES.md
git add NOTES.md
git commit -m "Add trip notes file"
git switch -c feature/rename-notes
git mv NOTES.md TRIP-NOTES.md
git commit -m "Rename notes file to trip notes"
git switch main
git mv NOTES.md JOURNAL.md
git commit -m "Rename notes file to journal"
git merge feature/rename-notes
```

Expected output:

```text
CONFLICT (rename/rename): NOTES.md renamed to JOURNAL.md in HEAD and to TRIP-NOTES.md in feature/rename-notes.
Automatic merge failed; fix conflicts and then commit the result.
```

`git status` shows all three names:

```bash
git status
```

```text
Unmerged paths:
  (use "git add <file>..." to mark resolution)
  (use "git rm <file>..." to mark resolution)

	added by us:     JOURNAL.md
	both deleted:    NOTES.md
	added by them:   TRIP-NOTES.md
```

Decide the name. Here the trip-notes name is
the better one, so keep it and drop the other
two entries:

```bash
git rm JOURNAL.md
git add TRIP-NOTES.md
git rm NOTES.md
git commit -m "Merge branch 'feature/rename-notes'"
ls
cat TRIP-NOTES.md
```

Expected output:

```text
trip notes
```

The `git rm NOTES.md` step surprises people:
the file is already gone from disk, but its
index entry is still marked unmerged, and the
merge cannot commit until every unmerged entry
is resolved. `git rm` on a file that is already
deleted resolves the entry.

If the other name had been the right one, the
moves mirror: `git rm TRIP-NOTES.md`,
`git add JOURNAL.md`, `git rm NOTES.md`.

One thing that does *not* conflict, and is
worth knowing: one side renames a file while
the other side only edits it. Modern Git
follows the rename and applies the edit to the
new name on its own — the merge just works.
Rename conflicts need two renames (or a rename
against a delete), not a rename against an
edit.

## 4. git mergetool

So far you edited markers by hand, which is
the skill to learn first — it is the only
method that works everywhere. For a big conflict,
a merge tool shows both sides side by side:

```bash
git config --global merge.tool vimdiff
git config --global mergetool.prompt false
```

`vimdiff` ships with vim and needs nothing
installed. When a merge conflicts, run:

```bash
git mergetool
```

It opens each conflicted file with four panes:
local (your side), base (the common ancestor),
remote (their side), and the merged result at
the bottom. You pick changes into the result
pane, save, and quit — Git stages the file when
the tool exits cleanly.

Other tools work the same way once configured:
`meld`, `vscode` (`code --wait`), `opendiff`.
The tool does not change the rule: after the
tool closes, run the tests before you commit
the merge. A tool can hide a bad resolution
behind a clean-looking pane.

If you have no merge tool installed, skip this
section — hand-editing markers is the complete
skill, and the tool is only a convenience.

## 5. --ours and --theirs, used deliberately

`git checkout --ours -- <file>` and
`git checkout --theirs -- <file>` take a whole
file from one side. They are a shortcut, and
like every shortcut they are only safe when you
know what you are discarding:

- **Take theirs:** the other side rewrote the
  file and your side's change is obsolete. The
  generated-file case: a lock file or a build
  artifact the branch regenerated.
- **Take ours:** your side is authoritative and
  the branch's change to that file was a mistake
  or already applied another way.
- **Never take a side for a file you have not
  read.** The flags discard the other side's
  work silently — there is no marker left to
  review, and `git diff` against the merge
  commit is the only trace.

The deliberate version, used in this lab's
delete/modify section, names the reason in the
merge commit message: "keeping NOTES.md —
the branch deleted it by mistake" says what
happened; "resolved conflicts" says nothing.

## Troubleshooting

- **`git diff --check` still lists markers
  after you edited the file** — you missed one.
  Search: `git grep -n '<<<<<<<'`. Every marker
  line must go, including the `=======` and
  `>>>>>>>` lines.
- **You staged the resolution but the tests
  fail** — do not commit the merge. Fix the
  code, stage the fix, test again. The merge
  commit is not finished until the tests pass.
- **`git mergetool` says no tool is configured**
  — set one: `git config --global merge.tool
  vimdiff` (or `meld`, or `code --wait`).
- **A conflict in a file you did not touch** —
  check `git log --oneline --graph --all`. You
  are probably merging a different branch than
  you think, or merging into the wrong branch.
- **You resolved everything and `git commit`
  opens an editor with a huge message** — that
  is the merge message, including the conflicted
  files list. Keep it. It is the record of what
  the merge did.

## Check your work

- [ ] In `tangled-03`, `git log --oneline --graph --all` shows `feature/packing-weight` and `feature/export` both merged into `main`.
- [ ] `python3 -m pytest -q test_app.py` reports 2 failed, 3 passed in `tangled-03` — the same 2 failures as before the merge (the bad commit, still on `main`), plus the branch's weight test passing.
- [ ] `git grep -n '<<<<<<<'` returns nothing in any repo you touched.
- [ ] In `scratch-dm`, `NOTES.md` still exists with both lines, and the merge commit is in the log.
- [ ] In `scratch-rn`, `TRIP-NOTES.md` exists with the notes, and both `NOTES.md` and `JOURNAL.md` are gone.
- [ ] You can state, for each conflict you resolved, which side you kept and why.

Next: [Lab 04 — Hooks & Automation](../04-hooks-automation/README.md)
