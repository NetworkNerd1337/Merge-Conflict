# Lab 01 — Branching & Merging

A branch is a cheap pointer to a commit, not a
copy of the code. This lab merges one three ways
— fast-forward, merge commit, and a real conflict
you resolve by hand — and teaches you to read
`git log --graph`.

## The ideas

- **A branch is a pointer.** `git switch -c`
  creates one; `git log --graph --all` shows
  where they all point.
- **Fast-forward** happens when one side has not
  moved. No merge commit, no history of the
  merge itself.
- **A merge commit** has two parents and records
  the moment two lines of work rejoined.
- **A conflict is not an error.** It is Git
  stopping and asking you to decide. The markers
  show both sides; your job is to write the
  correct result, stage it, and commit.

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#1A1A1A", "primaryTextColor": "#4ADE80", "primaryBorderColor": "#22C55E", "lineColor": "#C9A86A", "tertiaryColor": "#38BDF8", "git0": "#4ADE80", "git1": "#38BDF8", "git2": "#C9A86A"}}}%%
gitGraph
    commit id: "starter"
    branch feature/checklist
    commit id: "Add checklist"
    checkout main
    merge feature/checklist id: "Fast-forward"
    branch feature/usage-note
    commit id: "Add tips"
    checkout main
    commit id: "Add requirements"
    merge feature/usage-note id: "Merge commit"
```

## What you will run

```bash
git switch -c feature/checklist
git merge feature/checklist
git log --oneline --graph --all
git merge feature/tagline
```

Full steps and the checklist are in
[labs/01-branching-merging/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/01-branching-merging/README.md).

Next: [Lab 02 — Rebasing & Rewriting](Lab-02-Rebasing-and-Rewriting)
