# Glossary

**Amend.** Rewrite the most recent commit with
`git commit --amend`. Same message unless you
change it, new hash, new content. See Lab 02.

**Branch.** A pointer to a commit. Creating one
copies nothing. See Lab 01.

**Cherry-pick.** Replay one commit onto your
current branch. Same change, same message, new
hash. See Lab 02 and Lab 06.

**Conflict.** Two sides changed the same lines
(or the same file in incompatible ways) and Git
stopped to ask you to decide. See Lab 01 and
Lab 03.

**Conflict marker.** The `<<<<<<<`, `=======`,
and `>>>>>>>` lines Git writes into a conflicted
file to show both sides. See Lab 01.

**Fast-forward.** A merge where one side has not
moved, so Git just moves the branch pointer.
No merge commit. See Lab 01.

**Fixup commit.** A commit whose message is
`fixup! <subject>`, made to be folded into its
target by an autosquash rebase. See Lab 05.

**Force-with-lease.** A force-push that fails
instead of overwriting if someone else pushed
to the branch since you last fetched. See Lab 05
and Lab 06.

**Hook.** A script Git runs at a point in its
workflow: before a commit, on a message, before
a push. See Lab 04.

**Merge commit.** A commit with two parents,
recording that two lines of work rejoined. See
Lab 01.

**Merge strategy.** What a PR landing does to
history: merge, squash, or rebase. See Lab 05.

**Rebase.** Replay a branch's commits onto a
new base, producing the same changes with new
hashes and linear history. See Lab 02.

**Reflog.** Git's log of where HEAD has been.
Unreachable commits stay recoverable from it
until garbage collection removes them. See
Lab 02.

**Reset.** Move the branch pointer. `--soft`
keeps changes staged, `--mixed` unstages them,
`--hard` discards them. See Lab 06.

**Revert.** A new commit that applies the exact
opposite of an earlier commit. The safe undo
for shared history. See Lab 06.

**Squash.** Fold one commit into another,
combining their changes (and, with `squash`,
their messages). See Lab 02 and Lab 05.

**Stash.** Park uncommitted changes on a stack
and restore a clean tree. See Lab 06.

Next: [Troubleshooting](Troubleshooting)
