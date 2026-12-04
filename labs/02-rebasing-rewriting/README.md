# Lab 02 — Rebasing & Rewriting History

## Goal

Move a branch onto newer work with `git rebase`,
rewrite a messy branch with interactive rebase,
fix a commit with `git commit --amend`, and
recover a commit that has vanished from the log
with the reflog. And learn the one rule that
governs all of it: never rewrite history someone
else already has.

Work in a fresh clean `trailhead` repo:

```bash
bash tools/tangle-generator.sh --clean trailhead-02
cd trailhead-02
```

(Use a fresh copy so the history here is exactly
what the lab describes.)

## 1. Rebase a feature branch onto main

A branch that was made yesterday is behind
`main` today. Merging would add a merge commit;
rebasing replays the branch's commits on top of
the new `main`, so history stays linear.

Build a branch with three small commits:

```bash
git switch -c feature/notes
printf 'trip notes\n' > NOTES.md
git add NOTES.md
git commit -m "Add trip notes file"
printf 'food notes\n' >> NOTES.md
git add NOTES.md
git commit -m "Add food notes"
printf 'water notes\n' >> NOTES.md
git add NOTES.md
git commit -m "Add water notes"
```

Now move `main` forward without the branch:

```bash
git switch main
echo "Built by Your Name, learning Git." >> README.md
git add README.md
git commit -m "Add builder credit to README"
git log --oneline --graph --all
```

Expected output, in shape:

```text
* <hash> Add builder credit to README (main)
| * <hash> Add water notes (feature/notes)
| * <hash> Add food notes
| * <hash> Add trip notes file
|/
* b778995 Add trailhead packing-list CLI
```

Rebase the branch onto `main`:

```bash
git switch feature/notes
git rebase main
git log --oneline --graph --all
```

Expected output:

```text
* <hash> Add water notes (feature/notes)
* <hash> Add food notes
* <hash> Add trip notes file
* <hash> Add builder credit to README (main)
* b778995 Add trailhead packing-list CLI
```

One straight line. The three branch commits
were replayed on top of `main` — same changes,
same messages, new hashes (the parent changed,
so the hash changed). That is the whole of
rebasing: it does not move commits, it makes new
ones that look like the old ones.

Merge it — this is now a fast-forward, because
the branch is directly ahead of `main`:

```bash
git switch main
git merge feature/notes
git branch -d feature/notes
```

## 2. Interactive rebase: squash, reword, drop

Three commits that say "add notes, add more
notes, add more notes" are one idea in three
pieces. Interactive rebase lets you rewrite the
branch before anyone else sees it.

Make a messy branch:

```bash
git switch -c feature/checklist-v2
printf '# Packing checklist\n\n- tent\n' > PACKING.md
git add PACKING.md
git commit -m "Add packing checklist"
printf -- '- stovee\n' >> PACKING.md
git add PACKING.md
git commit -m "Add stove to checklist"
printf -- '- sleeping bag\n' >> PACKING.md
git add PACKING.md
git commit -m "Add sleeping bag to checklist"
python3 - <<'EOF'
text = open("PACKING.md", encoding="utf-8").read()
open("PACKING.md", "w", encoding="utf-8").write(text.replace("stovee", "stove"))
EOF
git add PACKING.md
git commit -m "oops typo fix"
```

Four commits, and the last one has a message
that says nothing. Rewrite the last three:

```bash
git rebase -i HEAD~3
```

Your editor opens with a todo list:

```text
pick <hash> Add stove to checklist
pick <hash> Add sleeping bag to checklist
pick <hash> oops typo fix

# Rebase <hash>..<hash> onto <hash> (3 commands)
```

Change it to:

```text
pick <hash> Add stove to checklist
squash <hash> Add sleeping bag to checklist
fixup <hash> oops typo fix
```

Save and close. Git replays the commits: the
second is squashed into the first (and Git asks
you to combine the messages — keep "Add stove
and sleeping bag to checklist"), and the third
is folded in silently (`fixup` keeps the first
message and drops the second). The result:

```bash
git log --oneline -3
```

```text
<hash> Add stove and sleeping bag to checklist
<hash> Add packing checklist
<hash> Add water notes
```

The commands you will actually use:

| Command | What it does |
| --- | --- |
| `pick` | Keep the commit as it is |
| `reword` | Keep the change, rewrite the message |
| `squash` | Fold into the previous commit, combine messages |
| `fixup` | Fold into the previous commit, discard its message |
| `drop` | Remove the commit entirely |

`drop` deletes the commit's changes too — it is
gone from the branch, not stashed somewhere.
Only drop a commit you can afford to lose.

Finish the branch:

```bash
git switch main
git merge feature/checklist-v2
git branch -d feature/checklist-v2
```

## 3. Amend a commit

You committed, then noticed the typo — in the
commit you just made, not three commits back.
Do not make a "fix typo" commit on top. Fix the
commit itself:

```bash
git switch -c feature/typo-demo
echo "teh pack" >> NOTES.md
git add NOTES.md
git commit -m "Add typo note"
```

Now fix the file and fold the fix into that
same commit:

```bash
python3 - <<'EOF'
text = open("NOTES.md", encoding="utf-8").read()
open("NOTES.md", "w", encoding="utf-8").write(text.replace("teh pack", "the pack"))
EOF
git add NOTES.md
git commit --amend --no-edit
git log --oneline -1
git show --stat HEAD
```

Still one commit, and it now contains the fix.
`--amend` rewrites the most recent commit: new
content, new hash, same message (`--no-edit`
keeps the message; leave it off to rewrite the
message too).

Merge and clean up:

```bash
git switch main
git merge feature/typo-demo
git branch -d feature/typo-demo
```

## 4. When never to rebase

Everything in this lab rewrites history — new
hashes for old commits. That is safe only while
the history is yours alone. The rule:

**Never rebase, amend, or reset a branch someone
else has pulled.**

If you rebase a shared branch and push it, every
teammate who pulled the old version now has
commits that no longer exist upstream. Their
next pull produces duplicate commits, conflicts
with ghosts, and a long afternoon. The safe
moves on shared history are the ones that only
add: `git merge`, `git revert` (Lab 06), and new
commits on top.

The test is simple: if the branch has been
pushed and anyone else may have pulled it, do
not rewrite it. If it lives only on your machine,
rewrite freely — that is what branches are for.

## 5. Recover a lost commit with the reflog

Delete a branch and its commits vanish from
`git log`. They are not gone — Git keeps a log
of where HEAD has been, called the reflog, and
unreachable commits stay recoverable until Git's
garbage collection removes them (by default,
about 30 days for unreachable commits).

Try it on a scratch branch first:

```bash
git switch -c wip/scratch
echo "secret stash spot" > HIDDEN.md
git add HIDDEN.md
git commit -m "Add hidden note"
git switch main
git branch -D wip/scratch
git log --oneline --all --grep="hidden note"
```

Nothing — the commit is in no branch. Now the
reflog:

```bash
git reflog
```

Expected output, in shape (newest first):

```text
<hash> HEAD@{0}: checkout: moving from wip/scratch to main
<hash> HEAD@{1}: commit: Add hidden note
<hash> HEAD@{2}: checkout: moving from main to wip/scratch
...
```

There it is: `HEAD@{1}` is the commit. Bring it
back:

```bash
git cherry-pick <hash>
git log --oneline -1
```

(The hash is the one from your reflog, not the
one printed here.) `cherry-pick` replays a
commit onto your current branch — the same tool
Lab 06 uses to move one commit between branches.

Now the real one. The tangled repo has a commit
that vanished the same way — the `--dry-run`
flag, made on a branch that was deleted:

```bash
cd ..
bash tools/tangle-generator.sh tangled-02
cd tangled-02
git log --all --oneline --grep="dry-run"
```

Empty — no branch contains it. But:

```bash
git log -g --oneline --grep="dry-run"
```

```text
<hash> HEAD@{3}: commit: Add --dry-run flag to add command
```

`git log -g` walks the reflog instead of the
branch history. Recover it the same way:

```bash
git checkout main
git cherry-pick <hash>
git log --oneline -3
python3 app.py add tent --dry-run
```

Expected output:

```text
Would pack tent.
```

The flag works, and the commit is on `main`
now. (The capstone makes you do the whole
rescue as part of a bigger mess — this was the
rehearsal.)

## Troubleshooting

- **Rebase stops with a conflict** — resolve it
  exactly like a merge conflict (Lab 01): edit
  the file, remove the markers, `git add` it,
  then `git rebase --continue`. Or bail out with
  `git rebase --abort` — the branch returns to
  before the rebase.
- **Interactive rebase opened an editor you do
  not know** — check `git config --get
  core.editor`. Set it to an editor you know
  (Lab 00). If you are already stuck in vim,
  `:q!` quits without saving, and the rebase
  never starts.
- **You squashed the wrong commits** — if the
  rebase just finished, the old branch tip is in
  the reflog: `git reflog` shows it, and `git
  reset --hard HEAD@{n}` puts it back. That is
  safe here because the branch is yours alone.
- **`git log --all --grep` finds nothing but the
  commit exists** — `--all` only covers branches
  and tags. The reflog is not a branch. Use
  `git log -g`.

## Check your work

- [ ] `git log --oneline --graph` in `trailhead-02` is a single straight line after the rebase and merge — no merge commits.
- [ ] `git log --oneline` shows one commit "Add stove and sleeping bag to checklist", not three.
- [ ] `git log --oneline -1` after the amend shows the typo commit with the fix already in it.
- [ ] In `tangled-02`, `git log --oneline --grep="dry-run"` finds the commit on `main`, and `python3 app.py add tent --dry-run` prints "Would pack tent."
- [ ] `python3 -m pytest -q test_app.py` passes in both repos (4 passed in `trailhead-02`; the tangled repo still has the bad commit, so 2 fail there — that is expected until the capstone).

Next: [Lab 03 — Merge Conflicts, Deep Dive](../03-merge-conflicts/README.md)
