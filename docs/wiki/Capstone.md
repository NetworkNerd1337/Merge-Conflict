# Capstone — The Repo Is a Mess

It is a Monday morning. The tests fail on
`main`. A feature branch cannot merge. A commit
a teammate swears they made is nowhere in the
log. And there is a pull request that cannot
merge cleanly.

## The four breaks

1. **A bad commit already on main** — "Fix list
   ordering" replaced the name-matching removal
   with `items.pop()`. Two tests fail.
2. **Divergent branches with conflicting
   merges** — `feature/packing-weight` conflicts
   in `app.py` and `README.md`;
   `feature/export` merges cleanly.
3. **A commit that vanished from the log** —
   the `--dry-run` flag, on a deleted branch.
   Only the reflog knows it.
4. **A branch that cannot merge cleanly** — the
   weight branch is the PR that cannot land
   until its conflicts are resolved.

## The fix, in order

1. Revert the bad commit — shared history is
   never rewritten.
2. Recover the lost commit from the reflog with
   cherry-pick.
3. Merge the weight branch, keeping both sides,
   and test before committing the merge.
4. Merge the export branch.

## Proof

```bash
bash labs/capstone/break-it.sh
bash labs/capstone/verify.sh tangled-repo
bash labs/capstone/fix-it.sh tangled-repo
bash labs/capstone/verify.sh tangled-repo
```

`verify.sh` must fail on the tangled repo (five
of eight checks) and pass on the fixed one
(eight of eight). Then write the incident report
from the template.

Full steps and the checklist are in
[labs/capstone/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/capstone/README.md).

Next: [Glossary](Glossary)
