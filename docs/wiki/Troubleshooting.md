# Troubleshooting

**`git: command not found`.** Git is not
installed, or not on your PATH. Reinstall and
open a new terminal. See [Lab 00](Lab-00-Setup).

**`gh auth status` says you are not logged in.**
Run `gh auth login` again and complete the
browser step. See [Lab 00](Lab-00-Setup).

**`check-env.sh` fails on the editor check.**
Set one: `git config --global core.editor
"nano"`, or export `EDITOR` in your shell. See
[Lab 00](Lab-00-Setup).

**The merge opened an editor and you are stuck
in vim.** Press `Esc`, type `:wq`, press
`Enter`. Or set your editor to something you
know. See [Lab 01](Lab-01-Branching-and-Merging).

**`git commit` says nothing to commit after you
resolved a conflict.** You forgot `git add` on
the resolved file. Until it is staged, Git still
counts it as unresolved. See
[Lab 01](Lab-01-Branching-and-Merging).

**`git diff --check` still lists markers after
you edited the file.** You missed one. Search:
`git grep -n '<<<<<<<'`. See
[Lab 03](Lab-03-Merge-Conflicts).

**Rebase stops with a conflict.** Resolve it
like a merge conflict, `git add` the file, then
`git rebase --continue`. Or bail out with
`git rebase --abort`. See
[Lab 02](Lab-02-Rebasing-and-Rewriting).

**The hooks do not run at all.** Check
`git config --get core.hooksPath` — it must
print `.githooks`. If it prints nothing, run
`install-hooks.sh` again. See
[Lab 04](Lab-04-Hooks-and-Automation).

**A hook blocks a commit you need to make right
now.** Fix the problem the hook found. If you
are certain the hook is wrong, bypass it once
with `--no-verify` — and then fix the hook. See
[Lab 04](Lab-04-Hooks-and-Automation).

**Push after rebase rejected.** The branch has
new hashes. Use `--force-with-lease`, not
`--force`. See [Lab 05](Lab-05-Pull-Requests-and-Review)
and [Lab 06](Lab-06-Undoing-and-Recovery).

**`git reset --hard` deleted work you wanted.**
Check `git reflog` immediately — the old tip is
there until garbage collection runs. See
[Lab 06](Lab-06-Undoing-and-Recovery).

**`verify.sh` fails on "working tree is clean".**
You have uncommitted changes or untracked files
in `tangled-repo`. `git status` shows what;
commit it or remove it. See
[Capstone](Capstone).

**`verify.sh` fails on "no conflict markers".**
A file still has markers in it. `git grep -n
'<<<<<<<'` finds them. See
[Capstone](Capstone).

Next: [Contributing](Contributing)
