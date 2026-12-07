# Merge Conflict

A learning lab for teaching Git and GitHub by
breaking a real repo on purpose (branching,
rebasing, resolving genuine conflicts, hooks,
and the pull-request workflow) and then
untangling the mess with evidence instead of
guesses.

> Your merge has conflicts. Your main has a bad
> commit. A commit your teammate swears they made
> is nowhere in the log. This series teaches you
> to fix all three, and to build the habits that
> would have prevented them. You run the Git
> commands. You read the markers. You prove the
> result with the tests.

[![Labs](https://img.shields.io/badge/labs-8-brightgreen)](https://github.com/NetworkNerd1337/Merge-Conflict)
[![Cost](https://img.shields.io/badge/cost-%240-blue)](https://github.com/NetworkNerd1337/Merge-Conflict)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)
[![CI](https://github.com/NetworkNerd1337/Merge-Conflict/actions/workflows/ci.yml/badge.svg)](https://github.com/NetworkNerd1337/Merge-Conflict/actions/workflows/ci.yml)

## Who this is for

Novice to intermediate learners. You have used
Git: cloned a repo, committed, maybe merged
once and been scared by the result. No deep Git
experience is assumed. Lab 01 starts from
"what is a branch?" and the capstone expects
you to have done the labs in order.

## The reference environment

One starter repo, generated locally by a script
no simulators, no mocked merges. The starter
project is trailhead, a tiny Python packing-list
CLI (about 40 lines), small enough that Git is
the hard part and real enough that the hooks lab
has something genuine to run.

`tools/tangle-generator.sh` builds the repo the
labs work against, with a deliberately tangled
history: divergent branches, a bad commit on
`main`, a lost commit recoverable only from the
reflog, and conflicting edits to the same files.
Every conflict you resolve is a genuine merge,
not a scripted exercise.

Labs 00 to 04 and 06 work fully offline against
local repos. Labs 05 and the capstone run
against your own real GitHub repo. A free
account is the only account needed, and nothing
is paid for anywhere in the series. No Docker:
Git is the tool.

## The labs

| Lab | Title | What you learn |
| --- | --- | --- |
| [00](labs/00-setup) | Setup | Git, `gh`, your first commit and push |
| [01](labs/01-branching-merging) | Branching & Merging | Pointers, fast-forward, merge commits, your first conflict |
| [02](labs/02-rebasing-rewriting) | Rebasing & Rewriting | Rebase, interactive rebase, amend, the reflog |
| [03](labs/03-merge-conflicts) | Merge Conflicts, Deep Dive | Content, delete/modify, rename conflicts; mergetool; ours/theirs |
| [04](labs/04-hooks-automation) | Hooks & Automation | pre-commit, commit-msg, pre-push, and what hooks cannot do |
| [05](labs/05-pull-requests-review) | Pull Requests & Review | Fork, PR, review, fixups, merge vs squash vs rebase, protected branches |
| [06](labs/06-undoing-recovery) | Undoing & Disaster Recovery | Revert vs reset, stash, cherry-pick, force-with-lease, pushed secrets |
| [Capstone](labs/capstone) | The Repo Is a Mess | Divergent branches, a bad commit, a lost commit, an unmergeable PR |

## Quick start

```bash
bash tools/check-env.sh
bash tools/tangle-generator.sh --clean trailhead
cd trailhead
```

Then start Lab 00.

## Answers

**Spoiler warning.** `labs/capstone/fix-it.sh` is the capstone answer key. It carries out the four fixes the capstone teaches on the tangled repo, so run it only when you are stuck.

Labs 01 to 06 have no answer scripts. Each lab's README walks through its own steps, so reading ahead in a lab can give those away too.

Try each lab on your own first. Using these when you are truly stuck is fine.

## The series

This is one of six labs in the Infrastructure Fundamentals Series. Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick any of them, start at Lab 00, and go in order inside that repo. You don't need to have done the others first.

- [Permission Denied](https://github.com/NetworkNerd1337/Permission-Denied): Linux fundamentals on a real Ubuntu VM
- [It's Always DNS](https://github.com/NetworkNerd1337/Its-Always-DNS): DNS and networking with BIND and Unbound
- [Blind Spot](https://github.com/NetworkNerd1337/Blind-Spot): observability with Prometheus, Grafana, Loki and Tempo
- [SELECT \* FROM Chaos](https://github.com/NetworkNerd1337/Select-Star-From-Chaos): databases and SQL, with PostgreSQL in Docker
- **Merge Conflict** (this repo): Git and GitHub, untangling a real repo
- [Works On My Machine](https://github.com/NetworkNerd1337/Works-On-My-Machine): self hosting with Docker Compose

More series live on the [Learning Labs](https://ryanthomashuff.com/learning-labs/) page.

