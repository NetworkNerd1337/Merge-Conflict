"""Prove the tangle generator builds the repo the labs
claim: divergent branches, a bad commit on main, a lost
commit recoverable only from the reflog, genuine conflicts
on merge — and that the capstone verifier fails on the
tangled repo and passes on the fixed one."""
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GENERATOR = ROOT / "tools" / "tangle-generator.sh"
VERIFY = ROOT / "labs" / "capstone" / "verify.sh"
FIXIT = ROOT / "labs" / "capstone" / "fix-it.sh"


def _git_env(tmp_path):
    # A git identity for the commits fix-it.sh makes,
    # via a throwaway global config — the test must not
    # depend on (or touch) the developer's real config.
    config = tmp_path / "gitconfig"
    config.write_text(
        "[user]\n\tname = Test Fixer\n\temail = fixer@example.com\n"
        "[init]\n\tdefaultBranch = main\n"
    )
    env = dict(os.environ)
    env["GIT_CONFIG_GLOBAL"] = str(config)
    env["GIT_CONFIG_NOSYSTEM"] = "1"
    # So verify.sh's `python3 -m pytest` finds the same
    # pytest this test process runs under.
    env["PATH"] = os.path.dirname(sys.executable) + ":" + env["PATH"]
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    return env


def _run(*args, cwd, env, check=True):
    result = subprocess.run(
        args, cwd=str(cwd), capture_output=True, text=True, env=env
    )
    if check and result.returncode != 0:
        raise AssertionError(
            f"{args} failed in {cwd}:\n{result.stdout}\n{result.stderr}"
        )
    return result


def _generate(tmp_path, env, *extra):
    target = tmp_path / "tangled"
    _run("bash", str(GENERATOR), *extra, str(target), cwd=ROOT, env=env)
    return target


def test_generator_is_deterministic(tmp_path):
    env = _git_env(tmp_path)
    first = _generate(tmp_path / "a", env)
    second = _generate(tmp_path / "b", env)
    hashes = []
    for repo in (first, second):
        out = _run("git", "rev-list", "--all", cwd=repo, env=env)
        hashes.append(sorted(out.stdout.split()))
    assert hashes[0] == hashes[1], "two runs produced different history"
    assert len(hashes[0]) == 5, f"expected 5 commits, got {len(hashes[0])}"


def test_tangled_repo_has_the_claimed_shape(tmp_path):
    env = _git_env(tmp_path)
    repo = _generate(tmp_path, env)
    branches = _run(
        "git", "branch", "--format=%(refname:short)", cwd=repo, env=env
    ).stdout.split()
    assert set(branches) == {"main", "feature/packing-weight", "feature/export"}
    # Divergent: the merge base of main and the weight
    # branch is the starter commit, not either tip.
    base = _run(
        "git", "merge-base", "main", "feature/packing-weight", cwd=repo, env=env
    ).stdout.strip()
    main_tip = _run("git", "rev-parse", "main", cwd=repo, env=env).stdout.strip()
    weight_tip = _run(
        "git", "rev-parse", "feature/packing-weight", cwd=repo, env=env
    ).stdout.strip()
    assert base != main_tip and base != weight_tip
    assert _run(
        "git", "log", "--format=%s", "-1", "main", cwd=repo, env=env
    ).stdout.strip() == "Fix list ordering"


def test_bad_commit_breaks_tests_on_main(tmp_path):
    env = _git_env(tmp_path)
    repo = _generate(tmp_path, env)
    _run("git", "checkout", "-q", "main", cwd=repo, env=env)
    result = _run(
        sys.executable, "-m", "pytest", "-q", "-p", "no:cacheprovider",
        "test_app.py", cwd=repo, env=env, check=False,
    )
    assert result.returncode != 0
    assert "2 failed, 2 passed" in result.stdout
    # The weight branch is green — the bug lives on main only.
    _run("git", "checkout", "-q", "feature/packing-weight", cwd=repo, env=env)
    _run(
        sys.executable, "-m", "pytest", "-q", "-p", "no:cacheprovider",
        "test_app.py", cwd=repo, env=env,
    )


def test_lost_commit_is_in_the_reflog_only(tmp_path):
    env = _git_env(tmp_path)
    repo = _generate(tmp_path, env)
    in_branches = _run(
        "git", "log", "--all", "--format=%s", "--grep=dry-run",
        cwd=repo, env=env,
    ).stdout.strip()
    assert in_branches == "", "lost commit is reachable from a branch"
    in_reflog = _run(
        "git", "log", "-g", "--format=%s", "--grep=dry-run",
        cwd=repo, env=env,
    ).stdout.strip()
    assert "Add --dry-run flag to add command" in in_reflog


def test_weight_merge_conflicts_for_real(tmp_path):
    env = _git_env(tmp_path)
    repo = _generate(tmp_path, env)
    _run("git", "checkout", "-q", "main", cwd=repo, env=env)
    # The dry-run commit has to be back on main first:
    # without it, main's side of the `add` command has
    # nothing for the branch's --weight flag to collide
    # with, and app.py merges cleanly.
    lost = _run(
        "git", "log", "-g", "--format=%H", "--grep=dry-run",
        cwd=repo, env=env,
    ).stdout.strip().splitlines()[-1]
    _run("git", "cherry-pick", lost, cwd=repo, env=env)
    result = _run(
        "git", "merge", "feature/packing-weight",
        cwd=repo, env=env, check=False,
    )
    assert result.returncode != 0, "weight merge should conflict"
    for path in ("app.py", "README.md"):
        assert "<<<<<<<" in (repo / path).read_text(), f"{path} has no markers"
    _run("git", "merge", "--abort", cwd=repo, env=env)
    # The export branch merges cleanly — the contrast
    # is part of the lesson.
    _run("git", "merge", "feature/export", cwd=repo, env=env)


def test_clean_mode_has_one_commit(tmp_path):
    env = _git_env(tmp_path)
    target = tmp_path / "clean"
    _run("bash", str(GENERATOR), "--clean", str(target), cwd=ROOT, env=env)
    out = _run("git", "log", "--oneline", cwd=target, env=env)
    assert out.stdout.strip().splitlines() == [
        "b778995 Add trailhead packing-list CLI"
    ]


def test_verify_fails_on_tangled_and_passes_on_fixed(tmp_path):
    env = _git_env(tmp_path)
    repo = _generate(tmp_path, env)
    failed = _run(
        "bash", str(VERIFY), str(repo), cwd=ROOT, env=env, check=False
    )
    assert failed.returncode != 0, "verify.sh passed on a tangled repo"
    assert "5 failed" in failed.stdout
    _run("bash", str(FIXIT), str(repo), cwd=ROOT, env=env)
    passed = _run("bash", str(VERIFY), str(repo), cwd=ROOT, env=env)
    assert "8 passed, 0 failed" in passed.stdout
