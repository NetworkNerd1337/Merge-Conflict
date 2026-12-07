# Merge Conflict

A learning lab for teaching Git and GitHub by
breaking a real repo on purpose (branching,
rebasing, resolving genuine conflicts, hooks,
and the pull-request workflow) and then
untangling the mess with evidence instead of
guesses.

[![Labs](https://img.shields.io/badge/labs-8-brightgreen)](https://github.com/NetworkNerd1337/Merge-Conflict)
[![Cost](https://img.shields.io/badge/cost-%240-blue)](https://github.com/NetworkNerd1337/Merge-Conflict)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/LICENSE)
[![CI](https://github.com/NetworkNerd1337/Merge-Conflict/actions/workflows/ci.yml/badge.svg)](https://github.com/NetworkNerd1337/Merge-Conflict/actions/workflows/ci.yml)

## Pick a path

| If you… | Start here |
| --- | --- |
| Have never configured Git | [Lab 00: Setup](Lab-00-Setup), then go in order |
| Have merged once and been scared by the result | [Lab 01: Branching & Merging](Lab-01-Branching-and-Merging) |
| Want to see the tangled repo at once | [The Reference Environment](The-Reference-Environment) |
| Are stuck on something | [Troubleshooting](Troubleshooting) |
| Want the terms defined | [Glossary](Glossary) |

## The labs

| Lab | Title | What you will do |
| --- | --- | --- |
| 00 | [Setup](Lab-00-Setup) | Install Git, configure it, push your first commit |
| 01 | [Branching & Merging](Lab-01-Branching-and-Merging) | Fast-forward, merge commits, your first real conflict |
| 02 | [Rebasing & Rewriting](Lab-02-Rebasing-and-Rewriting) | Rebase, interactive rebase, amend, the reflog |
| 03 | [Merge Conflicts, Deep Dive](Lab-03-Merge-Conflicts) | Content, delete/modify, and rename conflicts; mergetool |
| 04 | [Hooks & Automation](Lab-04-Hooks-and-Automation) | pre-commit, commit-msg, pre-push, and what hooks cannot do |
| 05 | [Pull Requests & Review](Lab-05-Pull-Requests-and-Review) | Fork, PR, review, fixups, merge vs squash vs rebase |
| 06 | [Undoing & Recovery](Lab-06-Undoing-and-Recovery) | Revert vs reset, stash, cherry-pick, force-with-lease, pushed secrets |
| Capstone | [The Repo Is a Mess](Capstone) | Four breaks at once (diagnose, fix, prove, write it up |

## The reference environment

One starter repo, generated locally by
`tools/tangle-generator.sh`) no simulators, no
mocked merges. The starter project is trailhead,
a tiny Python packing-list CLI, with a
deliberately tangled history: divergent
branches, a bad commit on `main`, a lost commit
recoverable only from the reflog, and
conflicting edits to the same files.

## Current state

| Item | State |
| --- | --- |
| Labs | 8 (00 to 06 + capstone) |
| Reference environment | trailhead CLI + tangle-generator, Git only, no Docker |
| Cost | $0, everything runs on your laptop |
| License | Apache 2.0 |

## Where this wiki comes from

These pages live in the repository under `docs/wiki/` and are published here automatically on every push to `main`. To change a page, edit the file in the repo and open a pull request, never edit pages directly in the wiki editor, because the next publish overwrites them.

See [Maintaining This Wiki](Maintaining-This-Wiki).

## Why this is free and not for sale

The whole series is $0 and runs on a laptop. Git and GitHub's free tier are all it needs, and there is nothing to buy. The labs are here to teach, not to sell.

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

Next: [Contents](Contents)
