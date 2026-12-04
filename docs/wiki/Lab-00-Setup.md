# Lab 00 — Setup

Git installed and configured, a GitHub account
with the `gh` CLI authenticated, a clean starter
repo on your machine, and a first commit pushed
to your own GitHub repo.

## The ideas

- **Pinned versions:** Git **2.56.1**, `gh`
  CLI **2.106.1**, Python 3.12, pytest 9.2.0.
  Git 2.40 is the minimum — distro packages lag
  (Ubuntu 24.04 ships 2.43.0), so anything from
  2.40 up passes `check-env.sh`, with a warning
  below 2.56.1.
- **Identity first:** every commit records an
  author. Set `user.name`, `user.email`,
  `init.defaultBranch main`, and an editor before
  anything else.
- **Prove readiness:** `tools/check-env.sh`
  runs ten checks. Run it again whenever a later
  lab fails strangely.

## What you will run

```bash
git --version
gh auth login
bash tools/check-env.sh
bash tools/tangle-generator.sh --clean trailhead
```

Full steps and the checklist are in
[labs/00-setup/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/00-setup/README.md).

Next: [Lab 01 — Branching & Merging](Lab-01-Branching-and-Merging)
