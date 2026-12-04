# Lab 06 — Undoing & Disaster Recovery

## Goal

Undo things safely. `revert` vs `reset` and
which one is safe on shared history, `stash`,
`cherry-pick`, force-push with `--force-with-lease`
instead of `--force`, and the "I pushed secrets"
drill — what actually fixes it and what does not.

The rule that runs this whole lab: **adding a
commit can always be undone by adding another
commit; rewriting history can only be undone by
everyone who has the old history.** Prefer the
first kind.

Work in a fresh clean `trailhead` repo:

```bash
bash tools/tangle-generator.sh --clean trailhead-06
cd trailhead-06
```

## 1. Revert: the safe undo for shared history

Make a bad commit on `main`, the way the
capstone's bad commit landed:

```bash
printf 'tent\nstove\n' > PACKING.md
git add PACKING.md
git commit -m "Add packing checklist"
printf 'sleeping bag\n' >> PACKING.md
git add PACKING.md
git commit -m "Add sleeping bag to checklist"
python3 - <<'EOF'
text = open("PACKING.md", encoding="utf-8").read()
open("PACKING.md", "w", encoding="utf-8").write(text.replace("stove", "stovee"))
EOF
git add PACKING.md
git commit -m "Fix stove spelling"
```

The last commit introduced a typo instead of
fixing one. Undo it with a revert — a new
commit that applies the exact opposite change:

```bash
git revert --no-edit HEAD
git log --oneline
cat PACKING.md
```

Expected output:

```text
<hash> Revert "Fix stove spelling"
<hash> Fix stove spelling
<hash> Add sleeping bag to checklist
<hash> Add packing checklist
b778995 Add trailhead packing-list CLI
```

The bad commit is still in history — and that
is the point. Anyone who pulled it keeps a
history that still makes sense; the revert is
just the next commit. `git show HEAD` shows the
typo being put back to "stove".

Revert works on any commit, not just HEAD:

```bash
git revert --no-edit <hash-of-"Add sleeping bag">
git log --oneline -3
```

The sleeping-bag line is gone, and the revert
commit says so. If a revert conflicts (the
later commits changed the same lines), resolve
it like a merge conflict and `git revert
--continue` — or bail out with `git revert
--abort`.

## 2. Reset: the private undo

Reset moves the branch pointer. It rewrites
history, so it is only for branches nobody else
has. The three modes differ in what happens to
your working tree:

| Mode | Branch pointer | Staged changes | Working tree |
| --- | --- | --- | --- |
| `--soft` | Moves | Kept staged | Untouched |
| `--mixed` (default) | Moves | Unstaged | Untouched |
| `--hard` | Moves | Discarded | Discarded |

Try them on a scratch branch — never on `main`:

```bash
git switch -c scratch/reset-demo
echo "scratch line" >> PACKING.md
git add PACKING.md
git commit -m "Add scratch line"
echo "another scratch line" >> PACKING.md
git add PACKING.md
git commit -m "Add another scratch line"
git log --oneline -3
```

`--soft`: keep the changes, unmake the commit:

```bash
git reset --soft HEAD~1
git log --oneline -2
git status --porcelain
```

The commit is gone, but `git status` shows the
change still staged — ready to be committed
differently. That is the "I committed too early"
fix.

`--mixed`: unstage as well:

```bash
git commit -m "Add another scratch line"
git reset --mixed HEAD~1
git status --porcelain
```

The change is still in the file, but unstaged.
That is the "I staged the wrong files" fix.

`--hard`: discard everything:

```bash
git reset --hard HEAD
git status --porcelain
git log --oneline -2
```

The uncommitted change is gone and the working
tree matches the commit. `--hard` destroys
uncommitted work with no undo — except the
reflog (Lab 02), which still has the old tip
for about 30 days. (Note the difference from
the previous two: `--hard HEAD` keeps HEAD
where it is and discards the work; `--hard
HEAD~1` would move HEAD back a commit as well.)

Clean up the scratch branch:

```bash
git switch main
git branch -D scratch/reset-demo
```

## 3. Stash: park work in progress

You are halfway through a change and need a
clean tree — to switch branches, to pull, to
test something. Stash puts the uncommitted
changes on a stack and restores the tree:

```bash
echo "unfinished thought" >> PACKING.md
git stash push -m "notes in progress"
git status --porcelain
git stash list
```

Expected output:

```text
stash@{0}: On main: notes in progress
```

The file is back to its committed state, and
the change is on the stack. Bring it back:

```bash
git stash pop
cat PACKING.md
git stash list
```

`pop` applies the top stash and drops it from
the stack. `apply` applies it and keeps it —
useful when you want the same change on two
branches. `git stash push --include-untracked`
stashes new files too; without it, untracked
files stay where they are, which surprises
people exactly once.

The thought was a demo — discard it so the
tree is clean for the next section:

```bash
git restore PACKING.md
git status --porcelain
```

If the pop conflicts (the branch moved on while
you were away), resolve it like a merge
conflict, then `git stash drop` — a conflicted
pop does not drop the stash, so your work is
still on the stack until you say otherwise.

## 4. Cherry-pick: one commit, another branch

Lab 02 used cherry-pick to rescue a lost
commit. Its everyday use is moving one commit
between branches without merging the whole
branch:

```bash
git switch -c feature/capacity-note
python3 - <<'EOF'
text = open("README.md", encoding="utf-8").read()
old = "Trailhead is a packing-list CLI.\n"
assert text.count(old) == 1
open("README.md", "w", encoding="utf-8").write(
    text.replace(old, old + "\n## Capacity\n\nTrailhead holds up to 10 items.\n"))
EOF
git add README.md
git commit -m "Document the capacity limit"
git switch main
git cherry-pick feature/capacity-note
git log --oneline -2
git branch -d feature/capacity-note
```

The commit now exists on `main` — same change,
same message, new hash — and the branch is
gone. If the cherry-pick conflicts, resolve it
like a merge conflict and `git cherry-pick
--continue`.

## 5. Force-push with --force-with-lease

You pushed a private branch, then amended it
(Lab 02). The push is rejected: the remote has
the old hash. The fix is a force-push — but
never a bare `--force`:

```bash
git switch -c feature/lease-demo
echo "lease" >> NOTES.md
git add NOTES.md
git commit -m "Add lease demo note"
git init --bare /tmp/trailhead-06-remote.git
git remote add origin /tmp/trailhead-06-remote.git
git push -u origin feature/lease-demo
```

(The bare repo keeps this lab offline. If you
have the `trailhead` GitHub remote from Lab 00,
use that instead of the bare repo.)

```bash
echo "lease amended" >> NOTES.md
git add NOTES.md
git commit --amend --no-edit
git push origin feature/lease-demo
```

Expected output:

```text
! [rejected] feature/lease-demo -> feature/lease-demo (non-fast-forward)
```

Now force-push — with a lease:

```bash
git push --force-with-lease origin feature/lease-demo
```

`--force-with-lease` says: overwrite the
remote branch, but only if it is still the
commit I last saw. If a teammate pushed to the
branch while you were amending, the lease
fails instead of silently discarding their
work. Bare `--force` overwrites whatever is
there, whoever pushed it. The difference is
one teammate's afternoon.

Never force-push `main`, and never force-push a
branch someone else uses. The lease protects
you from overwriting others; it does not make
rewriting shared history safe.

Clean up:

```bash
git push origin --delete feature/lease-demo
git switch main
git branch -D feature/lease-demo
```

## 6. The "I pushed secrets" drill

This is the drill everyone gets wrong once. A
secret — an API key, a token, a password — was
committed and pushed. Work through it with a
fake secret, so the motions are familiar before
they matter:

```bash
git switch -c scratch/secrets
echo "API_KEY=fake-secret-12345" > secrets.env
git add secrets.env
git commit -m "Add API key"
git log --all -p -- secrets.env | head -5
```

The secret is in history now. Here is what
fixes it and what does not:

**What does NOT fix it:**

- Deleting the file in a new commit. The secret
  is still in the old commit — `git log --all -p`
  shows it, and so does anyone who clones the
  repo.
- Reverting the commit. A revert adds a commit
  that undoes the change; the original commit
  still exists with the secret in it.
- Force-pushing a rewritten history without
  rotating the secret. Anyone who pulled before
  the rewrite still has it, and it may already
  be in a fork, a CI log, or a clone you do not
  know about.

**What DOES fix it:**

1. **Rotate the secret first.** Revoke the key
   where it was issued and make a new one. This
   is the only step that makes the leaked value
   useless, and it is the step people skip.
2. **Purge it from history** with
   `git filter-repo --replace-text` (or
   `--invert-paths` for a whole file). Install
   it with `pip install git-filter-repo`.
   `git filter-branch` is the legacy tool for
   this — slow, and it leaves the original refs
   in place unless you clean them up by hand.
3. **Force-push the rewritten history** to every
   branch that had it, and tell everyone who
   cloned the repo to re-clone. Their old clones
   still contain the secret.
4. **Check the hosting side.** GitHub keeps the
   commit reachable by its hash for a while even
   after a force-push — contact support to purge
   cached views, and check forks.

Now clean up the drill repo — it never needed
to be pushed anywhere:

```bash
git switch main
git branch -D scratch/secrets
rm -f secrets.env
```

And remember the order: rotate first, purge
second. Purging without rotating leaves a live
secret in everyone else's clone.

## Troubleshooting

- **`git revert` conflicts** — resolve the
  files, `git add` them, `git revert --continue`.
  Or `git revert --abort` to stop.
- **`git reset --hard` deleted work you wanted**
  — check `git reflog` immediately. The old tip
  is there until garbage collection runs. `git
  reset --hard HEAD@{n}` puts it back.
- **`git stash pop` says "Your local changes
  would be overwritten"** — commit or stash
  your current changes first, then pop. A stash
  cannot apply onto a dirty tree that touches
  the same lines.
- **Cherry-pick says the commit is empty** —
  the change is already on this branch (you
  cherry-picked it before, or merged the branch
  that had it). Use `git cherry-pick --skip`.
- **Force-push with lease fails** — someone
  pushed to the branch after you last fetched.
  Fetch, look at what they pushed, rebase your
  work onto it, and try again. Do not answer a
  failed lease with a bare `--force`.

## Check your work

- [ ] `git log --oneline` shows a `Revert "..."` commit on top of the bad commit, with the bad commit still in history below it.
- [ ] You can state what `--soft`, `--mixed`, and `--hard` each do to the index and the working tree.
- [ ] `git stash list` is empty after your pop.
- [ ] The capacity commit exists on `main` via cherry-pick, and its branch is deleted.
- [ ] A force-push with `--force-with-lease` succeeded, and you can say what the lease checks.
- [ ] You can state the four steps of the secrets drill in order, starting with rotating the secret.

Next: [Capstone — The Repo Is a Mess](../capstone/README.md)
