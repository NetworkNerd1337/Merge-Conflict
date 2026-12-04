# Lab 05 — Pull Requests & Review

The whole GitHub workflow for real: fork, clone,
branch, push, open a pull request, review
someone else's PR and request changes, address
review comments with fixup commits, and merge
with the strategy you actually want.

## The ideas

- **Fork model:** `origin` is your fork,
  `upstream` is the repo you forked from. You
  push to your fork; the PR asks upstream to
  take your branch.
- **A review says what is wrong, why it matters,
  and what would fix it.** "This is wrong" is
  not a review.
- **Fixup commits** answer a review comment on
  a specific commit; `git rebase -i --autosquash`
  folds them into their targets, so the branch
  reads as if the review never happened.
- **Merge** keeps the branch shape and adds a
  merge commit. **Squash** lands one commit and
  loses the branch's commits from `main`.
  **Rebase** keeps every commit on a straight
  line, with new hashes.
- **Protect main:** nothing lands except through
  a PR with an approving review. The capstone's
  bad commit — a direct push with no review and
  no tests — becomes impossible, not just
  discouraged.

## What you will run

```bash
gh repo fork NetworkNerd1337/Merge-Conflict --clone=false
gh pr create --title "Document the --store flag"
git commit --fixup <hash>
git rebase -i --autosquash main
git push --force-with-lease origin docs/store-flag
```

Full steps and the checklist are in
[labs/05-pull-requests-review/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/05-pull-requests-review/README.md).

Next: [Lab 06 — Undoing & Recovery](Lab-06-Undoing-and-Recovery)
