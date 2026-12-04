# Lab 03 — Merge Conflicts

The namesake lab: every kind of conflict Git can
produce, resolved for real — content conflicts
in the same lines, delete/modify and rename
conflicts, the same file edited on both sides in
different ways.

## The ideas

- **Resolve, test, then commit the merge.** A
  merge commit is a promise the result works.
  Run the tests before you make it.
- **Content conflicts** show both sides between
  `<<<<<<<` and `>>>>>>>`. Keep one side, the
  other, or both — but decide, and say why.
- **Delete/modify** is one side deleting a file
  the other edited. `git rm` accepts the
  deletion; `git checkout --ours` keeps the
  file.
- **Rename/rename** is two different new names
  for the same file. Pick one name, resolve all
  three index entries, then commit.
- **`--ours` and `--theirs` discard a whole
  file from one side.** Only use them when you
  know what you are discarding — and name the
  reason in the merge message.
- **`git mergetool`** shows both sides side by
  side, but it does not change the rule: test
  before you commit.

Full steps and the checklist are in
[labs/03-merge-conflicts/README.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/labs/03-merge-conflicts/README.md).

Next: [Lab 04 — Hooks & Automation](Lab-04-Hooks-and-Automation)
