# Lab 01 — Branching & Merging

## Goal

Understand what a branch actually is — a cheap
pointer to a commit, not a copy of the code — and
merge one three ways: fast-forward, merge commit,
and a real conflict you resolve by hand. By the
end you can read `git log --graph` and say, for
any commit, which branch it came from.

Work in the clean `trailhead` repo from Lab 00.
If you do not have it, build it again:

```bash
bash tools/tangle-generator.sh --clean trailhead
cd trailhead
```

## 1. Branches are pointers

A branch is a file that holds one commit hash.
Creating one costs nothing and copies nothing.
Prove it:

```bash
git switch -c feature/checklist
git log --oneline
```

Expected output:

```text
<your-hash> Add builder credit to README
b778995 Add trailhead packing-list CLI
```

Same history as `main` — the new branch points
at the same commit `main` points at. Now add a
commit on the branch only:

```bash
cat > PACKING.md <<'EOF'
# Packing checklist

- tent
- stove
- sleeping bag
EOF
git add PACKING.md
git commit -m "Add packing checklist"
git log --oneline --graph --all
```

Expected output:

```text
* <hash> Add packing checklist (feature/checklist)
* <your-hash> Add builder credit to README (main)
* b778995 Add trailhead packing-list CLI
```

`main` has not moved. `git log --graph --all`
is the command to reach for whenever you are
unsure where you are: it shows every branch, and
the `*` lines are the commits.

## 2. Fast-forward merge

The branch is one commit ahead of `main`, and
`main` has not moved since the branch was made.
There is nothing to reconcile, so the merge just
moves the `main` pointer forward:

```bash
git switch main
git merge feature/checklist
```

Expected output:

```text
Updating <hash>..<hash>
Fast-forward
 PACKING.md | 5 +++++
 1 file changed, 5 insertions(+)
```

`Fast-forward` is the keyword. No merge commit
was created — `main` now points at the same
commit the branch did. Confirm:

```bash
git log --oneline --graph --all
```

Both labels sit on the same commit now. The
branch has done its job; delete it:

```bash
git branch -d feature/checklist
```

Git only lets `-d` delete a branch that is fully
merged. That is a safety rail, not a nuisance —
Lab 02 shows what `-D` does when you override it.

## 3. A real merge commit

Fast-forward only happens when one side has not
moved. Make both sides move:

```bash
git switch -c feature/usage-note
cat >> README.md <<'EOF'

## Tips

Pack heavy things close to your back.
EOF
git add README.md
git commit -m "Add packing tips to README"
git switch main
python3 - <<'EOF'
text = open("README.md", encoding="utf-8").read()
old = "Trailhead is a packing-list CLI.\n"
assert text.count(old) == 1
open("README.md", "w", encoding="utf-8").write(
    text.replace(old, old + "\n## Requirements\n\nPython 3.12 or newer.\n"))
EOF
git add README.md
git commit -m "Add requirements section to README"
```

The branch added a Tips section at the end of the
file; `main` added a Requirements section after
the intro, in a different place. Two changes to
different parts of the same file merge cleanly.
Merge:

```bash
git merge feature/usage-note
```

Expected output:

```text
Merge made by the 'ort' strategy.
 README.md | 8 ++++++++
 1 file changed, 8 insertions(+)
```

No `Fast-forward` this time. Git created a
merge commit — a commit with two parents — to
record that two lines of work came together:

```bash
git log --oneline --graph --all
```

Expected output, in shape:

```text
*   <hash> Merge branch 'feature/usage-note' (main)
|\
| * <hash> Add packing tips to README (feature/usage-note)
* | <hash> Add requirements section to README
|/
* <hash> Add packing checklist
* <hash> Add builder credit to README
* b778995 Add trailhead packing-list CLI
```

Read it bottom-up: the two lines diverge after
the checklist commit and rejoin at the merge.
`git show <merge-hash>` lists both parents.

Delete the branch:

```bash
git branch -d feature/usage-note
```

## 4. Your first real conflict

Same file, same lines, different words — Git
cannot decide for you, and it will not guess:

```bash
git switch -c feature/tagline
python3 - <<'EOF'
text = open("README.md", encoding="utf-8").read()
old = "Trailhead is a packing-list CLI."
assert text.count(old) == 1
open("README.md", "w", encoding="utf-8").write(
    text.replace(old, "Trailhead is a packing-list CLI. Pack light, hike far."))
EOF
git add README.md
git commit -m "Add tagline to README"
git switch main
python3 - <<'EOF'
text = open("README.md", encoding="utf-8").read()
old = "Trailhead is a packing-list CLI."
assert text.count(old) == 1
open("README.md", "w", encoding="utf-8").write(
    text.replace(old, "Trailhead is a packing-list CLI. Your pack, your rules."))
EOF
git add README.md
git commit -m "Add tagline to README"
git merge feature/tagline
```

Expected output:

```text
Auto-merging README.md
CONFLICT (content): Merge conflict in README.md
Automatic merge failed; fix conflicts and then commit the result.
```

`git status` now tells you exactly what is
happening:

```bash
git status
```

```text
You have unmerged paths.
  (fix conflicts and run "git commit")
  (use "git merge --abort" to abort the merge)

Unmerged paths:
  (use "git add <file>..." to mark resolution)
	both modified:   README.md
```

Open `README.md` and find the markers:

```text
<<<<<<< HEAD
Trailhead is a packing-list CLI. Your pack, your rules.
=======
Trailhead is a packing-list CLI. Pack light, hike far.
>>>>>>> feature/tagline
```

Three parts: `<<<<<<< HEAD` marks the start of
your side (the branch you are on — `main`), the
`=======` line divides it from their side, and
`>>>>>>> feature/tagline` marks the end. Your job
is to write the line the file should actually
have, and delete all three markers. Neither side
is wrong — keep both sentences:

```text
Trailhead is a packing-list CLI. Your pack, your rules. Pack light, hike far.
```

Then tell Git the file is resolved and commit
the merge:

```bash
git add README.md
git status
git commit
```

`git commit` with no message opens your editor
with a merge message already filled in — keep
it, save, and close. Then check the graph:

```bash
git log --oneline --graph --all
python3 -m pytest -q test_app.py
```

The tests pass — the merge changed a README
line, not code, but run them anyway. That habit
is the whole of Lab 03's rule: resolve, test,
then commit the merge. Here the order is
resolve, stage, test, commit; the point is the
same — the merge commit should never be the
moment you discover the merge was wrong.

Clean up:

```bash
git branch -d feature/tagline
```

## 5. What to remember

- **A branch is a pointer.** `git switch -c`
  creates one; `git log --graph --all` shows
  where they all point.
- **Fast-forward** happens when one side has not
  moved. No merge commit, no history of the
  merge itself.
- **A merge commit** has two parents and records
  the moment two lines of work rejoined.
- **A conflict is not an error.** It is Git
  stopping and asking you to decide. The markers
  show both sides; your job is to write the
  correct result, stage it, and commit.
- **`git merge --abort`** is always available
  while a merge is unresolved. It puts everything
  back to before the merge, and nothing is lost.

## Troubleshooting

- **"Already up to date" when you expected a
  merge** — the branch is already an ancestor of
  your branch. You merged it already, or you are
  on the wrong branch. Check `git branch --show-current`.
- **The merge opened an editor and you are stuck
  in vim** — press `Esc`, type `:wq`, press
  `Enter`. Or set your editor to something you
  know: `git config --global core.editor "nano"`.
- **You resolved the file but `git commit` says
  nothing to commit** — you forgot `git add
  README.md`. Until the file is staged, Git still
  counts it as unresolved.
- **You want out of the merge entirely** —
  `git merge --abort`. The repo returns to the
  state before `git merge`, including your
  uncommitted work (if the merge had not touched
  those files).

## Check your work

- [ ] `git log --oneline --graph --all` shows a fast-forward (no merge commit for the checklist), a merge commit for the usage note, and a merge commit for the tagline.
- [ ] `README.md` contains both tagline sentences and no `<<<<<<<` markers anywhere in the repo (`git grep -n '<<<<<<<'` returns nothing).
- [ ] `python3 -m pytest -q test_app.py` reports 4 passed.
- [ ] `git status` is clean and `git branch` shows only `main`.

Next: [Lab 02 — Rebasing & Rewriting](../02-rebasing-rewriting/README.md)
