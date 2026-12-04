# The Reference Environment

One starter repo, generated locally by a script
— no simulators, no mocked merges. The starter
project is trailhead, a tiny Python packing-list
CLI: `app.py` (about 40 lines), `test_app.py`
(about 20 lines), and a README. It is small on
purpose, so Git is the hard part, and real
enough that the hooks lab has something genuine
to run.

## The tangled repo

`tools/tangle-generator.sh` builds the repo the
labs work against. Without `--clean`, it has a
deliberately tangled history:

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#1A1A1A", "primaryTextColor": "#4ADE80", "primaryBorderColor": "#22C55E", "lineColor": "#C9A86A", "tertiaryColor": "#38BDF8", "git0": "#4ADE80", "git1": "#38BDF8", "git2": "#C9A86A", "git3": "#22C55E"}}}%%
gitGraph
    commit id: "Add trailhead CLI"
    branch feature/packing-weight
    commit id: "Add weight field"
    checkout main
    commit id: "Add capacity limit"
    commit id: "Fix list ordering"
    branch feature/export
    commit id: "Add export command"
    checkout main
```

- **main:** starter → capacity commit → bad
  commit ("Fix list ordering", which breaks
  `remove_item` and makes two tests fail).
- **feature/packing-weight:** diverged from the
  starter, adds a weight field; merging it into
  `main` conflicts in `app.py` and `README.md`.
- **feature/export:** diverged from the starter,
  adds an export command; merges cleanly.
- **The lost commit:** "Add --dry-run flag",
  made on a branch that was deleted — in no
  branch, recoverable from the reflog.

The generator is deterministic: fixed author,
committer, and timestamps, so repeated runs
produce the same history. With `--clean` it
builds just the starter commit — the clean
starting point Labs 00 and 01 use.

## Why real Git, not a sandbox

The whole point of the series is the muscle
memory of resolving a conflict for real —
reading markers, choosing sides, testing the
merge. A fake merge teaches none of it. Git is
already on the learner's machine; the labs just
give it something real to chew on.

Labs 00–04 and 06 work fully offline against
local repos. Labs 05 and the capstone run
against the learner's own real GitHub repo — a
free account is the only account needed.

## The tools

| Tool | What it does |
| --- | --- |
| `tools/tangle-generator.sh` | Builds the clean or tangled trailhead repo |
| `tools/check-env.sh` | Ten checks that the machine is ready |
| `labs/capstone/verify.sh` | Eight checks that a tangled repo is fixed |
| `labs/capstone/break-it.sh` | Builds a fresh tangled repo for the capstone |
| `labs/capstone/fix-it.sh` | The capstone answer key |

Full steps are in
[labs/00-setup/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/00-setup/README.md).

Next: [Lab 00 — Setup](Lab-00-Setup)
