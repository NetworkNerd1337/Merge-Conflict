# Lab 05 — Pull Requests & Review

## Goal

Do the whole GitHub workflow for real: fork,
clone, branch, push, open a pull request, review
someone else's PR and request changes, address
review comments with fixup commits, and merge
with the strategy you actually want. Then learn
what each merge strategy does to history — by
doing all three against a local remote and
reading the graph.

This lab needs a real GitHub account (Lab 00).
The web-UI parts — opening a PR in the browser,
reviewing in the browser — cannot be verified by
an automated check, and the series does not
pretend otherwise: CI verifies the merge
strategies against a local remote, and this lab
verifies the human parts by having you do them.

## 1. Fork, clone, branch

You need a repo you do not own to fork. Fork
the series repo itself:

```bash
gh repo fork NetworkNerd1337/Merge-Conflict --clone=false
```

That creates `Merge-Conflict` under your
account. Clone your fork:

```bash
gh repo clone <your-username>/Merge-Conflict merge-conflict-fork
cd merge-conflict-fork
git remote -v
```

Expected output:

```text
origin	https://github.com/<your-username>/Merge-Conflict.git (fetch)
origin	https://github.com/<your-username>/Merge-Conflict.git (push)
upstream	https://github.com/NetworkNerd1337/Merge-Conflict.git (fetch)
upstream	https://github.com/NetworkNerd1337/Merge-Conflict.git (push)
```

Two remotes: `origin` is your fork, `upstream`
is the repo you forked from. That split is the
whole fork model — you push to your fork, and
the PR asks upstream to take your branch.

Make a branch and a real change. Fix something
small and genuine: the trailhead README says
nothing about the `--store` flag in its usage
section, so add it:

```bash
git switch -c docs/store-flag
python3 - <<'EOF'
text = open("starter/README.md", encoding="utf-8").read()
old = "Items live in `trailhead.json` in the current\ndirectory (use `--store` to pick another file)."
assert text.count(old) == 1
open("starter/README.md", "w", encoding="utf-8").write(
    text.replace(old, old + "\n\n```bash\npython3 app.py --store my-pack.json list\n```"))
EOF
git add starter/README.md
git commit -m "Document the --store flag in the starter README"
git push -u origin docs/store-flag
```

## 2. Open the pull request

With the `gh` CLI:

```bash
gh pr create --title "Document the --store flag" --body "The starter README mentioned --store in passing but showed no example. This adds one."
```

Or in the web UI: open your fork on GitHub and
click the green "Compare & pull request" banner.
Either way, read the PR page after it opens:
the title, the description, the diff, and the
checks. A PR is a proposal, and the description
is the cover letter — "what changed and why" in
two sentences, not "fixed stuff".

## 3. Review a PR and request changes

You cannot review your own PR with fresh eyes,
so review a teammate's — or, if you are working
alone, review your own PR as if you were the
maintainer, in a second clone, the next day.
The mechanics are the same either way:

```bash
gh pr list
gh pr view <number>
gh pr checkout <number>
```

Read the diff line by line:

```bash
gh pr diff <number>
```

Leave a review that requests changes:

```bash
gh pr review <number> --request-changes --body "The example is good, but it uses my-pack.json without saying where that file comes from. Name it after the example in the usage section above it, or say it is created by the add command."
```

Or do it in the web UI: Files changed → Review
changes → Request changes. The point of the
exercise is the stance, not the tool: a review
says what is wrong, why it matters, and what
would fix it. "This is wrong" is not a review.

## 4. Address review comments with fixup commits

The author answers review comments by adding
commits to the same branch — the PR updates
automatically. The clean way to answer a
comment on a specific commit is a fixup commit:

```bash
git log --oneline -1
git commit --fixup <hash>
```

`--fixup <hash>` creates a commit whose message
is `fixup! <original subject>`. It changes the
right lines but does not touch history yet.
When the branch is ready, squash the fixups
into their targets:

```bash
git rebase -i --autosquash main
```

`--autosquash` moves each fixup commit directly
under its target and marks it `fixup`, so the
interactive todo list is already correct — you
just save and close. The result is a branch
whose commits read as if the review never
happened, with no "address review comments"
commit in the history.

Then push the rewritten branch. It has new
hashes, so the push must force — with a lease,
never bare:

```bash
git push --force-with-lease origin docs/store-flag
```

(Lab 06 explains why `--force-with-lease` and
never `--force`.)

## 5. Merge strategies: what each does to history

A PR with three commits can land three ways.
Do all three against a local bare remote, so
you can read the graph for each:

```bash
cd /tmp
rm -rf strat-remote.git strat-work
git init -q --bare strat-remote.git
git clone -q strat-remote.git strat-work
cd strat-work
git config user.name "Lab Tester"
git config user.email "lab@example.com"
printf 'one\n' > file.txt
git add file.txt
git commit -qm "Add first line"
git push -q -u origin main
git switch -qc feature/three
printf 'two\n' >> file.txt
git add file.txt
git commit -qm "Add second line"
printf 'three\n' >> file.txt
git add file.txt
git commit -qm "Add third line"
git push -q -u origin feature/three
```

**Merge commit** — the default. The branch's
commits land as they are, plus a merge commit:

```bash
git switch -q main
git merge --no-ff feature/three -m "Merge branch 'feature/three'"
git log --oneline --graph
```

```text
*   <hash> Merge branch 'feature/three'
|\
| * <hash> Add third line
| * <hash> Add second line
|/
* <hash> Add first line
```

History keeps the branch's shape. The merge
commit is the record that these commits arrived
together as one PR.

**Squash** — one commit for the whole PR:

```bash
git reset -q --hard origin/main
git merge --squash feature/three
git commit -qm "Add second and third lines"
git log --oneline --graph
```

```text
* <hash> Add second and third lines
* <hash> Add first line
```

The branch's three commits are gone from
`main`'s history — replaced by one commit with
all three changes. Clean history, and the PR's
individual commits are lost. (They still exist
on the branch, until the branch is deleted.)

**Rebase** — the branch's commits replayed onto
`main`, no merge commit:

```bash
git reset -q --hard origin/main
git rebase main feature/three
git switch -q main
git merge --ff-only feature/three
git log --oneline --graph
```

```text
* <hash> Add third line
* <hash> Add second line
* <hash> Add first line
```

A straight line, with every commit preserved.
The cost: the commits have new hashes, and the
branch is rewritten — which is why rebase
merging is only safe for branches nobody else
has pulled.

| Strategy | History | Branch commits | Merge commit |
| --- | --- | --- | --- |
| Merge | Branch shape kept | Preserved | Yes |
| Squash | One commit | Lost from main | No |
| Rebase | Straight line | Preserved, new hashes | No |

Which to choose is a team decision, not a
technical one. This repo uses merge commits:
the branch shape is the record of what was
reviewed together.

## 6. Protect main

A PR workflow without a protected `main` is a
suggestion. Protect it — in the web UI under
Settings → Branches → Add branch protection
rule, or with the API:

```bash
gh api repos/<your-username>/trailhead/branches/main/protection \
  -X PUT -f required_status_checks='{"strict":true,"contexts":[]}' \
  -f enforce_admins=true \
  -f required_pull_request_reviews='{"required_approving_review_count":1}' \
  -f restrictions=null
```

That says: nothing lands on `main` except
through a PR, with at least one approving
review. The bad commit from the capstone — a
direct push to `main` with no review and no
tests — becomes impossible, not just
discouraged. Add CI as a required check once
you have it, and the protection covers tests
too.

Why `main` and not every branch: `main` is the
branch everyone builds from. A broken feature
branch costs one person an afternoon; a broken
`main` costs everyone a morning.

## Troubleshooting

- **`gh pr create` says no commits between
  branches** — you are pushing the same branch
  you branched from, or you pushed nothing.
  Check `git status` and `git log --oneline
  main..HEAD`.
- **The PR shows the wrong base** — `gh pr
  create` defaults to the default branch of the
  upstream repo. Use `--base <branch>` if you
  meant another one.
- **`--autosquash` did nothing** — the fixup
  commit's message must start with exactly
  `fixup! <subject of the target commit>`. If
  you typed the message by hand and it does not
  match, autosquash cannot find the target.
  Use `git commit --fixup <hash>` and let Git
  write the message.
- **Push after rebase rejected** — the branch
  has new hashes. Use `--force-with-lease`, not
  `--force` (Lab 06 explains why).
- **The merge strategy section's `git reset
  --hard` scares you** — good instinct, and
  Lab 06 covers it properly. Here the repo is
  a scratch repo in /tmp with nothing in it you
  need, and the reset is what lets you try all
  three strategies on the same history.

## Check your work

- [ ] Your fork has a branch with a real change, pushed to `origin`.
- [ ] A PR is open (or merged) against the upstream repo, with a title and a description that say what and why.
- [ ] You left at least one review that requests a specific change and says why.
- [ ] A fixup commit was squashed into its target with `--autosquash`, and the branch was pushed with `--force-with-lease`.
- [ ] You can draw, from memory, what merge, squash, and rebase each do to a three-commit branch.
- [ ] `main` on your `trailhead` repo requires a PR with an approving review.

Next: [Lab 06 — Undoing & Disaster Recovery](../06-undoing-recovery/README.md)
