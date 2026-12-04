# Verification

How this series was checked before it was published,
and what is still only proven by CI. Nothing here is
claimed that was not actually run.

## Verified live on this machine

- **pytest: 22 passed, 0 failed**
  (`PYTHONDONTWRITEBYTECODE=1 python -m pytest tests/
  -q -p no:cacheprovider` in a venv with pytest 9.2.0
  and PyYAML 6.0.4). The suite covers: lab structure,
  wiki links resolve, the Next chain closes, shell
  shebangs and `bash -n` (including the extensionless
  hooks), in-memory `py_compile`, the starter CLI
  (add/list/remove/duplicate), the starter tests
  (4 passed), check-env.sh's exact ten checks, the
  three hooks' contents, the CI one-liner rule, the
  capstone drill's fail-then-pass shape, no Docker
  dependency, 19 wiki pages, no placeholders or
  attribution, and the tangle generator (determinism,
  branch shape, bad commit, lost commit, real
  conflicts, clean mode, verify fail-then-pass).
- **ShellCheck clean** (`--severity=warning`) on all
  9 shell scripts and all 3 hooks; **bash -n clean**
  on the same.
- **All 2 YAML files parse** (both workflows),
  including `.github` explicitly.
- **tangle-generator verified live:** two runs produce
  identical history (same hashes); clean mode produces
  exactly one commit (`b778995 Add trailhead
  packing-list CLI`); the tangled repo has the claimed
  shape (main + feature/packing-weight +
  feature/export, divergent with the starter as merge
  base, bad commit "Fix list ordering" on main,
  lost --dry-run commit in the reflog only).
- **Starter app verified live:** CLI add/list/remove/
  duplicate behaves as documented; `pytest` reports
  4 passed; on main of a tangled repo 2 tests fail
  and on the weight branch 5 pass.
- **check-env.sh verified live:** 10 passed, 0 failed
  with a stubbed `gh` (authenticated), including the
  git-version warning showing for git 2.43.0 while
  the check still passes.
- **Hooks verified live:** bad message blocked,
  trailing whitespace blocked, uncompilable Python
  blocked, good commit passes, `fixup!` message
  passes, pre-push blocks a push with failing tests,
  pre-push passes once tests are green (revert +
  push). Note: this VM's git wrapper disables
  repo-configured hooks by design (see "Environment
  notes"), so the local runs passed the hooks path
  per-command (`git -c core.hooksPath=.githooks`);
  GitHub runners use real git, where the installed
  `core.hooksPath` applies on its own.
- **Every lab's git command sequence run live in
  throwaway repos under /tmp:** Lab 01
  (fast-forward, merge commit, conflict and
  resolution, graph matches the README); Lab 02
  (rebase to a straight line, interactive rebase
  squash + fixup to one commit, amend, reflog
  rescue of the dry-run commit); Lab 03 (content
  conflict with the corrected flow, delete/modify
  resolution with `--ours`, rename/rename conflict
  and resolution); Lab 04 (the full block/pass
  sequence, including the corrected revert fix);
  Lab 05 (merge, squash, and rebase strategies
  against a bare remote, with the graphs matching
  the README; fixup + `--autosquash` collapsing to
  one commit); Lab 06 (both reverts, reset modes,
  stash push/pop/restore, cherry-pick,
  `--force-with-lease` after a rejected push).
- **Capstone verified live both directions:**
  `verify.sh` fails 3 passed / 5 failed on a fresh
  tangled repo and passes 8 passed / 0 failed after
  `fix-it.sh` — run directly and through the
  break-it/fix-it scripts. The manual fix (revert,
  cherry-pick from reflog, hand-resolved weight
  merge, clean export merge, CLI smoke test of
  weight + dry-run + export) was done first by hand
  in /tmp, and `fix-it.sh` reproduces it.
- **CI drills simulated live:** every drill step from
  `.github/workflows/ci.yml` (Labs 01–06 and the
  capstone) was run in order against a copy of the
  repo in /tmp, with the venv Python on PATH and a
  throwaway git identity. All passed, including the
  two-clone collision producing real conflict markers
  and the Lab 04 hook blocks (with the per-command
  hooks-path override noted above).
- **Version pins written in as given** (verified live
  2026-12-04 before the build): Git **2.56.1**,
  `gh` CLI **2.106.1**, actions/checkout v7.0.1,
  actions/setup-python v7.1.0, pytest 9.2.0, PyYAML
  6.0.4, Python 3.12. Local environment here: git
  2.43.0, Python 3.12.3, ShellCheck 0.9.0 — used for
  local verification, never claimed as the pinned
  versions.

## Environment notes

- This VM's `git` is a wrapper (`hatch-git`) that
  treats repository config as untrusted: it strips
  repo-level keys git itself does not write
  (including `core.hooksPath`) and forces
  `core.hooksPath=/dev/null` for every command, so
  hooks never run from repo configuration here. That
  is a property of this sandbox, not of git. Hook
  behaviour was verified with an explicit per-command
  `-c core.hooksPath=.githooks`, which the wrapper
  documents as the caller's own choice and lets win.
  Nothing in the labs depends on this wrapper; the
  learner's machine runs real git.
- System `python3` on this machine has no pytest
  module. All local verification used a venv
  (`/tmp/mc-venv`, pytest 9.2.0, PyYAML 6.0.4) with
  its `bin` first on PATH, which is also how
  `verify.sh`'s `python3 -m pytest` was exercised.

## What was NOT verified

- **The real-GitHub PR flow** — `gh auth login`,
  `gh repo create`, `gh pr create`, reviewing in the
  web UI, and the branch-protection API call. All
  need a learner's GitHub account, and there is none
  here. The lab teaches the flow by having the
  learner do it, and the CI drill says so honestly
  in a comment: CI verifies only what each merge
  strategy does to history against a local bare
  remote. Do not claim the PR flow was tested.
- **The wiki publish workflow against real GitHub**
  — it needs the repo and the wiki stub (created by
  Ryan in the Wiki tab, as with the other series).
  Its structure is copied from the Blind Spot
  workflow, and its YAML parses.
- **Git 2.56.1 behaviour specifically** — local git
  is 2.43.0. The drills use only long-stable git
  features (merge, rebase, reflog, hooksPath,
  cherry-pick, stash), so version risk is minimal,
  but the pinned version itself was not run here.
- **The exact text of `gh` CLI output** (for
  example `gh auth status`) — the labs show the
  commands and the shape of the output, not
  verbatim transcripts, because no authenticated
  `gh` session exists on this machine.

## Bugs found and fixed

1. **Lab 01 step 3: two appends to the end of one
   file conflict.** The lab claimed the branch's
   appended Tips section and main's appended
   Requirements section would merge cleanly into a
   merge commit. Run live, they conflicted — two
   changes to the same location (end of file) are
   one conflict, not two clean appends. Fixed by
   moving main's edit to a different part of the
   file (a Requirements section after the intro),
   and the wording now says so.
2. **Lab 03 section 2: a false start with commands
   that fail.** The delete/modify section first
   showed a sequence that cannot work (editing a
   file on `main` that only exists on the branch)
   and then corrected itself in prose. The learner
   would have run failing commands. Removed the
   false start; only the clean sequence remains.
3. **Lab 02 interactive rebase: the "typo fix"
   commit was not a typo fix.** It appended a
   water-filter line while claiming to fix a typo.
   Restructured so the typo is real (`- stovee`
   committed, then corrected to `- stove`), and
   the fixup folds a genuine correction into the
   squashed commit. Verified live: the final file
   has tent, stove, sleeping bag.
4. **Lab 03 section 3: rename/edit does not
   conflict on modern Git.** The lab claimed one
   side renaming a file while the other edits it
   produces a rename/delete conflict. Run live on
   git 2.43, the ort strategy follows the rename
   and applies the edit — the merge succeeds with
   no conflict. Rewrote the section as
   rename/rename (both sides rename differently),
   which conflicts reliably, and recorded the
   rename/edit behaviour as a fact worth knowing.
   The resolution also needed a step the first
   attempt missed: after `git rm JOURNAL.md` and
   `git add TRIP-NOTES.md`, the old name's index
   entry is still unmerged (`DD NOTES.md`) and the
   commit is refused until `git rm NOTES.md`
   resolves it. The lab now includes that step.
5. **Lab 03 section 1: the weight merge does not
   conflict in app.py on raw main.** The lab
   claimed three hunks across two files and "5
   passed" after resolving. Run live, merging the
   weight branch into raw main conflicts only in
   README.md (one hunk) — `main`'s side of the
   `add` command has nothing for the branch's
   `--weight` flag to collide with until the
   dry-run commit is back on `main` — and the
   tests after resolving are "2 failed, 3 passed",
   not "5 passed", because the bad commit is still
   on `main`. Restructured the section: baseline
   pytest first (2 failed, 2 passed), recover the
   dry-run commit from the reflog (a Lab 02 skill),
   then merge (three hunks, as described), resolve,
   and compare against the baseline to prove the
   merge introduced no new failure. The same
   correction was applied to the repo test
   (`test_weight_merge_conflicts_for_real`), which
   had the same wrong assumption.
6. **Capstone README section 3: the dry-merge probe
   claimed three hunks.** On a fresh tangled repo
   (before any fix) the probe conflicts only in
   README.md; the app.py hunks appear in step 3,
   after the dry-run commit is recovered. The
   section now says exactly that.
7. **Lab 04 section 4: the break did not break
   what it claimed, and the fix was a no-op.** The
   `if True:` variant of the broken `remove_item`
   fails only one test, not the two the lab
   claimed — and the fix, `git checkout -- app.py`
   after the breaking change was already committed,
   restores the file to HEAD (which contains the
   break), leaving nothing to commit. Replaced the
   break with the capstone's real `pop()` version
   (2 failed, 2 passed, verified live) and the fix
   with `git revert --no-edit HEAD`.
8. **Lab 04 section 2: cleanup deleted a committed
   file.** After the trailing-whitespace exercise,
   `rm broken.py trail.txt` removed `trail.txt`,
   which had committed cleanly in the previous
   step — leaving a stray deletion in `git status`
   for the rest of the lab. Now removes only
   `broken.py`.
9. **Lab 06 section 2: `--hard HEAD~1` discarded
   both scratch commits.** The demo meant to show
   `--hard` discarding uncommitted work, but
   `HEAD~1` also moved HEAD back past the first
   scratch commit. Changed to `git reset --hard
   HEAD`, which discards the work and keeps HEAD,
   with the distinction explained.
10. **Lab 06 section 3: stash of an untracked file
    stashes nothing.** The demo appended to
    `NOTES.md`, which did not exist in the repo —
    `git stash push` ignores untracked files by
    default, so no stash was created and the
    following `git stash list` was empty. Changed
    to the tracked `PACKING.md`. The same trap was
    in the CI Lab 06 drill (PACKING.md does not
    exist in the tangled repo) — changed there to
    README.md.
11. **CI Lab 01 drill: wrong commit count.** The
    drill asserted 3 commits in the log; a clean
    starter plus one branch commit is 2. Fixed to
    2.
12. **check-env.sh: the git-version warning was
    swallowed.** The `check` helper redirected all
    output to /dev/null, so the "older than 2.56.1"
    warning never reached the learner. `check` now
    prints a passing check's output, indented. The
    `command -v` outputs that then became visible
    noise are silenced; the pytest version line is
    kept because it is informative.
13. **verify.sh: a missing pytest failed
    cryptically.** The pytest check printed nothing
    useful when pytest was not installed. It now
    checks for pytest first and says which lab step
    installs it, and failing checks print the tail
    of their output so a failure says why. A stray
    blank line for checks with no output was also
    suppressed.
14. **Verification-note, not a deliverable bug: a
    one-line Python file edit truncates before it
    reads.** During verification, `python3 -c
    "open('f','w').write(open('f').read()...)"`
    emptied PACKING.md — `open(...,'w')` is
    evaluated before the argument that reads the
    file. The labs all use the two-step heredoc
    form (read first, then write), which is
    correct; the one-liner form is a hazard and
    does not appear in any lab.

## Version pins that changed from the plan

None. Git 2.56.1, `gh` 2.106.1,
actions/checkout v7.0.1, actions/setup-python
v7.1.0, pytest 9.2.0, PyYAML 6.0.4, and Python
3.12 are all as specified in the task.
