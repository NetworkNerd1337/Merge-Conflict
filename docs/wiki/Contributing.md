# Contributing

This series is a teaching repo. Contributions that
make the labs clearer, more correct, or more honest
are welcome; contributions that make them cleverer are
not.

## What to fix

- A command that does not work as written.
- A version pin that has gone stale.
- An explanation that is wrong, or that a beginner
  cannot follow.
- A drill that passes when it should fail (or the
  reverse).

## What not to change

- Do not add a paid service. The series is $0.
- Do not make a lab reading-only. If the learner is
  not running a git command against a real repo, it
  is not a lab.
- Do not add a Docker dependency. Git is the tool
  for this series.
- Do not rewrite shared history in a lab's
  instructions. The labs teach revert for shared
  history and reset only for private branches.

## How to contribute

1. Open an issue describing the problem, with the lab
   and the step number.
2. Or open a pull request against `main`. Keep it
   small: one lab, one fix.
3. Check your change the way CI does: `pytest`,
   `shellcheck`, and the lab itself, run by hand
   against a real repo.

See the full file in the repo:
[CONTRIBUTING.md](https://github.com/NetworkNerd1337/Merge-Conflict/blob/main/CONTRIBUTING.md).

Next: [Roadmap](Roadmap)
