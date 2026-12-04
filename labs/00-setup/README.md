# Lab 00 — Setup

## Goal

Git installed and configured, a GitHub account with
the `gh` CLI authenticated, a clean starter repo on
your machine, and a first commit pushed to your own
GitHub repo. Everything after this lab assumes this
one is done — if a later lab fails in a strange way,
come back here and run `check-env.sh` again.

## Pinned versions

These are the versions the series was written
against, verified when the series was built:

| Tool | Version | Released |
| --- | --- | --- |
| Git | **2.56.1** | 2026-11-11 |
| `gh` CLI | **2.106.1** | 2026-12-04 |
| Python | 3.12 | — |
| pytest | 9.2.0 | — |

Git 2.56.1 is a security release (CVE-2026-111760).
Your distro almost certainly ships something
older — Ubuntu 24.04 ships 2.43.0 — and that is
fine. The labs need Git 2.40 or newer, and
`check-env.sh` passes anything from 2.40 up, with
a warning below 2.56.1. Do not fight your package
manager over the last patch release; do upgrade if
you are below 2.40.

## 1. Install Git

Check what you have first:

```bash
git --version
```

You need 2.40 or newer. If you have nothing, or
something older:

- **macOS:** `brew install git` (or install the
  Xcode command line tools: `xcode-select --install`).
- **Ubuntu / Debian:** `sudo apt update && sudo apt install git`.
- **Windows:** install Git for Windows from
  git-scm.com — it includes Git Bash, which is the
  shell the labs assume.

Run `git --version` again after installing.

## 2. Install the GitHub CLI

```bash
gh --version
```

You need 2.106.1 or newer. Install it:

- **macOS:** `brew install gh`.
- **Ubuntu / Debian:** `sudo apt install gh`
  (or follow the GitHub CLI install page for the
  latest release).
- **Windows:** `winget install GitHub.cli`.

## 3. Tell Git who you are

Every commit records an author name and email.
Use your real name and the email on your GitHub
account, so your commits link to your profile:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Set the default branch to `main` and pick an
editor Git will open for commit messages and
interactive rebases:

```bash
git config --global init.defaultBranch main
git config --global core.editor "nano"
```

Use whatever editor you like — `vim`, `code
--wait`, `nano`. The point is that Git knows
which one to open; Lab 02's interactive rebase
opens it, and a missing editor is a confusing
failure there.

Check it all landed:

```bash
git config --global --list
```

Expected output (with your values):

```text
user.name=Your Name
user.email=you@example.com
init.defaultbranch=main
core.editor=nano
```

## 4. Authenticate with GitHub

```bash
gh auth login
```

Choose GitHub.com, HTTPS, and log in with your
browser. Then prove it worked:

```bash
gh auth status
```

Expected output:

```text
Logged in to github.com account <your-username>
```

If you do not have a GitHub account yet, create
one first — a free account is all the series
needs. Labs 00–04 and 06 work fully offline
against local repos, so you can do most of the
series before this step, but Lab 05 and the
capstone need a real remote.

## 5. Get the lab repo

Clone this series repo (or download it — but
cloning means you can pull updates later):

```bash
git clone https://github.com/NetworkNerd1337/Merge-Conflict.git
cd Merge-Conflict
```

## 6. Prove your machine is ready

```bash
bash tools/check-env.sh
```

Ten checks. Expected output on a ready machine:

```text
PASS: git is installed
PASS: git is at least 2.40 (2.56.1 recommended)
PASS: git user.name is set
PASS: git user.email is set
PASS: default branch is main
PASS: git editor is configured
PASS: gh CLI is installed
PASS: gh is authenticated
PASS: python3 is installed
PASS: pytest is installed

10 passed, 0 failed.
```

Two notes on that output. First, if your Git is
older than 2.56.1 you will see a warning under the
version check — that is a warning, not a failure,
and the check still passes. Second, if pytest is
missing, install it with `pip install pytest`
(or `pipx install pytest`); Lab 04's hooks run it.

## 7. Build the clean starter repo

The labs work on a small Python CLI called
trailhead — a packing-list tool, about 40 lines.
The generator script builds it:

```bash
bash tools/tangle-generator.sh --clean trailhead
cd trailhead
git log --oneline
```

Expected output:

```text
b778995 Add trailhead packing-list CLI
```

(The hash is fixed — the generator is
deterministic — so yours should match exactly.)

Look at what you have:

```bash
ls
python3 app.py add tent
python3 app.py list
python3 -m pytest -q test_app.py
```

Expected output:

```text
Packed tent.
tent
4 passed in 0.02s
```

## 8. First commit and push

Make a change of your own, so the first commit in
this repo is yours, not the generator's. Add your
name to the pack:

```bash
python3 app.py add "Your Name's pack"
git status
git add trailhead.json
```

Wait — `git status` should show nothing to add.
`trailhead.json` is the app's data file, and the
starter `.gitignore` excludes it on purpose: your
pack is data, not code. So instead, add a line to
the README:

```bash
echo "Built by Your Name, learning Git." >> README.md
git add README.md
git commit -m "Add builder credit to README"
git log --oneline
```

Expected output:

```text
<your-hash> Add builder credit to README
b778995 Add trailhead packing-list CLI
```

Now push it to your own GitHub repo, so you have
a real remote from the start:

```bash
gh repo create trailhead --public --source=. --remote=origin --push
```

That creates an empty public repo called
`trailhead` on your account, adds it as `origin`,
and pushes `main`. If you would rather do it by
hand: create the repo in the GitHub web UI (empty,
no README), then:

```bash
git remote add origin https://github.com/<your-username>/trailhead.git
git push -u origin main
```

Either way, confirm it:

```bash
git remote -v
git status
```

## Troubleshooting

- **`git: command not found`** — Git is not
  installed, or not on your PATH. Reinstall and
  open a new terminal.
- **`gh auth status` says you are not logged
  in** — run `gh auth login` again and complete
  the browser step. The CLI cannot do anything
  with GitHub until this passes.
- **`check-env.sh` fails on the editor check** —
  set one: `git config --global core.editor
  "nano"`, or export `EDITOR` in your shell.
- **`check-env.sh` fails on the default branch
  check** — run `git config --global
  init.defaultBranch main`. Note this only affects
  repos created after you set it; repos you already
  made keep whatever branch they started with.
- **`gh repo create` says the repo already
  exists** — you ran it before, or the name is
  taken on your account. Use `git remote -v` to
  see what `origin` already points at.
- **pytest is not installed** — `pip install
  pytest`. If `pip` complains about an externally
  managed environment (Debian/Ubuntu), use `pip
  install --user pytest` or `pipx install pytest`.

## Check your work

- [ ] `git --version` reports 2.40 or newer.
- [ ] `gh auth status` says you are logged in.
- [ ] `bash tools/check-env.sh` reports 10 passed, 0 failed.
- [ ] `trailhead` has two commits: the starter commit and your README commit.
- [ ] `git push` succeeded and your `trailhead` repo is visible on GitHub.
- [ ] `python3 -m pytest -q test_app.py` reports 4 passed.

Next: [Lab 01 — Branching & Merging](../01-branching-merging/README.md)
