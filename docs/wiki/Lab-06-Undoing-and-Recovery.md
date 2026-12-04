# Lab 06 — Undoing & Recovery

Undo things safely. `revert` vs `reset` and
which one is safe on shared history, `stash`,
`cherry-pick`, force-push with
`--force-with-lease`, and the "I pushed secrets"
drill.

## The ideas

- **Revert is the safe undo for shared history:**
  a new commit that applies the opposite change.
  The bad commit stays in history, underneath
  the fix — and that is the point.
- **Reset moves the branch pointer.** `--soft`
  keeps changes staged, `--mixed` unstages them,
  `--hard` discards them. Only for branches
  nobody else has.
- **Stash parks uncommitted work.** `pop`
  applies and drops; `apply` applies and keeps.
- **Cherry-pick moves one commit** between
  branches — same change, same message, new
  hash.
- **Force-push with `--force-with-lease`, never
  bare `--force`.** The lease fails instead of
  silently discarding a teammate's push.
- **Pushed secrets:** rotate first, purge
  second. Deleting the file or reverting the
  commit leaves the secret in history.

## What you will run

```bash
git revert --no-edit HEAD
git reset --soft HEAD~1
git stash push -m "notes in progress"
git cherry-pick feature/capacity-note
git push --force-with-lease origin feature/lease-demo
```

Full steps and the checklist are in
[labs/06-undoing-recovery/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/06-undoing-recovery/README.md).

Next: [Capstone](Capstone)
