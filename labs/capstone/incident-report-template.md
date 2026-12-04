# Incident report — "The repo is a mess"

Copy this file to `incident-report.md` in your
capstone repo (or in this directory — it is
git-ignored here) and fill it in after the repo is
fixed and `verify.sh` passes.

## Summary

One paragraph: what was broken, in plain language.
A teammate who was not in the room should
understand what happened from this paragraph alone.

## Timeline

| When | What happened |
| --- | --- |
| | The bad commit landed on main |
| | The --dry-run commit vanished from the log |
| | The packing-weight branch diverged from main |
| | You started the cleanup |
| | verify.sh passed |

Times can be approximate — the order is what
matters, not the clock.

## What was wrong (four things)

1. **Divergent branches with conflicting merges:**
   what conflicted, and in which files?
2. **A bad commit already on main:** which commit,
   what did it break, and how did you prove it was
   broken before you fixed it?
3. **A commit that vanished from the log:** which
   commit, and where did you find it?
4. **A branch that could not merge cleanly:** which
   branch, and what did the merge need before it
   could land?

## How each one was fixed

For each of the four: the command(s) you ran, and
why that command instead of the alternative. In
particular:

- Why `git revert` for the bad commit, and not
  `git reset` or an amend?
- Why `git cherry-pick` for the lost commit, and
  where did the hash come from?
- For each conflict: which side did you keep, and
  why? (If you kept both, say so.)
- How did you prove the merge was correct before
  committing it? (Hint: the tests.)

## What we will do differently

- What check would have caught the bad commit
  before it landed on main? (Lab 04 has the answer.)
- What rule would have kept the --dry-run commit
  from being lost?
- What would you change about how branches are
  merged in this repo?

## Evidence

Paste the output of the final passing run:

```text
$ bash labs/capstone/verify.sh tangled-repo
...
```
