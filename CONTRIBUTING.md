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

## Style

- Short sentences. One idea per paragraph.
- Commands first, explanation after — the learner
  should be able to run the lab by reading the
  commands alone.
- Expected output shown for every command whose
  output matters. If the output can vary (hashes),
  say so and show the shape, not the literal hash.
- Every lab ends with a "Check your work" list the
  learner can actually check.
