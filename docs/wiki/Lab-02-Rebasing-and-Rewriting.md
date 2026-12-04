# Lab 02 — Rebasing & Rewriting

Move a branch onto newer work with `git rebase`,
rewrite a messy branch with interactive rebase,
fix a commit with `git commit --amend`, and
recover a commit that has vanished from the log
with the reflog.

## The ideas

- **Rebase replays commits.** Same changes,
  same messages, new hashes — because the parent
  changed, so the hash changed. History stays
  linear.
- **Interactive rebase** rewrites a branch
  before anyone else sees it: `pick`, `reword`,
  `squash`, `fixup`, `drop`.
- **`--amend` fixes the commit you just made.**
  One commit, new content, new hash, same
  message.
- **Never rewrite shared history.** If a branch
  has been pushed and anyone else may have pulled
  it, do not rebase, amend, or reset it.
- **The reflog remembers.** A deleted branch's
  commits vanish from `git log` but stay in
  `git reflog` — and `git log -g` searches it.

## What you will run

```bash
git rebase main
git rebase -i HEAD~3
git commit --amend --no-edit
git log -g --oneline --grep="dry-run"
git cherry-pick <hash>
```

Full steps and the checklist are in
[labs/02-rebasing-rewriting/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/02-rebasing-rewriting/README.md).

Next: [Lab 03 — Merge Conflicts](Lab-03-Merge-Conflicts)
