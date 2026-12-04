# Lab 04 — Hooks & Automation

Put automation in the repo so the bad commit
from the capstone could never have landed: three
hooks — pre-commit, commit-msg, pre-push — each
one watched blocking a real mistake.

## The ideas

- **Hooks live in the repo, not on one machine.**
  They are kept in `.githooks/` and Git is
  pointed at them with `core.hooksPath`, because
  `.git/hooks` is never cloned.
- **pre-commit** blocks trailing whitespace and
  Python that does not compile.
- **commit-msg** enforces the message format:
  imperative subject, capitalised, 10 to 72
  characters, no trailing period.
- **pre-push** runs the tests before anything
  leaves the machine. This is the hook that would
  have caught the capstone's bad commit.
- **What hooks cannot do:** they cannot stop
  `--no-verify`, they cannot run on a machine
  that has not installed them, and they cannot
  check what they cannot see. Real enforcement
  lives on the server — protected branches and
  CI.

## What you will run

```bash
bash labs/04-hooks-automation/install-hooks.sh .
git commit -m "wip"
git push origin main
```

Full steps and the checklist are in
[labs/04-hooks-automation/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/04-hooks-automation/README.md).

Next: [Lab 05 — Pull Requests & Review](Lab-05-Pull-Requests-and-Review)
