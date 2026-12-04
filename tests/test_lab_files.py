"""Structure checks for the lab tree: every lab has a README
with a Check-your-work list, every script (including the
extensionless hooks) has a shebang and passes bash -n, every
config parses, the starter app works, check-env.sh has
exactly ten checks, and the tree is clean of placeholders
and attribution."""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LABS = sorted((ROOT / "labs").iterdir())
FORBIDDEN = ["TODO", "FIXME", "XXX", "lorem ipsum"]
# Assembled from parts so this file itself does not contain the
# literal strings it is checking for.
ATTRIBUTION = ["Built by " + "Muse", "Co-authored-by", "Muse"]


def test_every_lab_has_a_readme_with_check_your_work():
    for lab in LABS:
        readme = lab / "README.md"
        assert readme.is_file(), f"{lab.name} has no README.md"
        assert "Check your work" in readme.read_text(), (
            f"{lab.name}/README.md has no 'Check your work' section"
        )


def test_shell_scripts_have_shebangs_and_parse():
    scripts = [p for p in ROOT.rglob("*.sh") if ".git" not in p.parts]
    # The hooks have no .sh extension, so the glob above
    # misses them — they are scripts too, and CI checks
    # them explicitly for the same reason.
    scripts += list((ROOT / "labs" / "04-hooks-automation" / "hooks").iterdir())
    assert scripts, "no shell scripts found"
    for script in scripts:
        first = script.read_text().splitlines()[0]
        assert first.startswith("#!"), f"{script} has no shebang"
        result = subprocess.run(
            ["bash", "-n", str(script)], capture_output=True, text=True
        )
        assert result.returncode == 0, (
            f"bash -n failed for {script}: {result.stderr}"
        )


def test_python_compiles():
    files = [p for p in ROOT.rglob("*.py") if ".git" not in p.parts]
    assert files, "no Python files found"
    for path in files:
        # In-memory compile on purpose: `python -m py_compile`
        # writes a .pyc into the tree, and this repo must
        # stay free of __pycache__.
        compile(path.read_text(encoding="utf-8"), str(path), "exec")


def test_starter_app_cli_works(tmp_path):
    # The app is the thing the hooks lab and the
    # capstone run tests against — prove add, list,
    # and remove behave before any lab trusts them.
    app = ROOT / "starter" / "app.py"
    env = {"PYTHONDONTWRITEBYTECODE": "1", "PATH": "/usr/bin:/bin"}
    store = str(tmp_path / "pack.json")
    base = [sys.executable, str(app), "--store", store]
    out = subprocess.run(base + ["add", "tent"], capture_output=True, text=True, env=env)
    assert out.stdout.strip() == "Packed tent."
    out = subprocess.run(base + ["add", "tent"], capture_output=True, text=True, env=env)
    assert out.returncode == 1
    assert out.stdout.strip() == "tent is already packed."
    out = subprocess.run(base + ["list"], capture_output=True, text=True, env=env)
    assert out.stdout.strip() == "tent"
    out = subprocess.run(base + ["remove", "tent"], capture_output=True, text=True, env=env)
    assert out.stdout.strip() == "Removed tent."
    out = subprocess.run(base + ["list"], capture_output=True, text=True, env=env)
    assert out.stdout == ""


def test_starter_tests_pass():
    result = subprocess.run(
        [sys.executable, "-m", "pytest", "-q", "-p", "no:cacheprovider",
         "test_app.py"],
        cwd=str(ROOT / "starter"),
        capture_output=True, text=True,
        env={"PYTHONDONTWRITEBYTECODE": "1", "PATH": "/usr/bin:/bin"},
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "4 passed" in result.stdout


def test_check_env_has_exactly_ten_checks():
    text = (ROOT / "tools" / "check-env.sh").read_text()
    checks = re.findall(r'^check "', text, re.MULTILINE)
    assert len(checks) == 10, f"expected 10 checks, found {len(checks)}"
    assert "2.40" in text and "2.56.1" in text


def test_hooks_exist_and_cover_the_three_gates():
    hooks = ROOT / "labs" / "04-hooks-automation" / "hooks"
    for name in ("pre-commit", "commit-msg", "pre-push"):
        assert (hooks / name).is_file(), f"hook {name} is missing"
    assert "py_compile" in (hooks / "pre-commit").read_text()
    assert "10-72" in (hooks / "commit-msg").read_text()
    assert "pytest" in (hooks / "pre-push").read_text()
    install = ROOT / "labs" / "04-hooks-automation" / "install-hooks.sh"
    assert "core.hooksPath" in install.read_text()


def test_ci_python_one_liners_have_no_embedded_newlines():
    # Regression test for the Blind Spot Lab 03 CI
    # failure: a multi-line `python3 -c '...'` inside a
    # YAML block scalar keeps the continuation lines'
    # indentation, and Python -c chokes on the leading
    # whitespace (IndentationError: unexpected indent).
    # Every -c program in ci.yml must be a single line.
    # Heredocs (`python3 - <<'EOF'`) are the escape
    # hatch, and are not matched here.
    text = (ROOT / ".github" / "workflows" / "ci.yml").read_text()
    for match in re.finditer(r"python3 -c '([^']*)'", text):
        program = match.group(1)
        assert "\n" not in program, (
            f"multi-line python3 -c program in ci.yml: {program[:80]!r}"
        )


def test_capstone_drill_fails_then_passes():
    # The capstone drill must assert verify.sh fails on
    # the tangled repo before asserting it passes on the
    # fixed one — asserting only the pass would let a
    # verifier that always passes slip through.
    text = (ROOT / ".github" / "workflows" / "ci.yml").read_text()
    capstone = text.split("Capstone drill")[1]
    assert "if bash labs/capstone/verify.sh capstone-tangled; then" in capstone
    assert "bash labs/capstone/fix-it.sh capstone-tangled" in capstone
    assert "bash labs/capstone/verify.sh capstone-tangled" in capstone


def test_no_docker_dependency():
    # Git is the tool for this series. No compose file,
    # no Dockerfile, no docker command in any script.
    assert not list(ROOT.rglob("docker-compose.yml"))
    assert not list(ROOT.rglob("Dockerfile"))
    for path in list(ROOT.rglob("*.sh")) + list(
        (ROOT / "labs" / "04-hooks-automation" / "hooks").iterdir()
    ):
        assert "docker" not in path.read_text(), f"{path} mentions docker"


def test_wiki_has_nineteen_pages():
    pages = list((ROOT / "docs" / "wiki").glob("*.md"))
    assert len(pages) == 19, f"expected 19 wiki pages, found {len(pages)}"


def test_no_placeholders_or_attribution():
    bad = []
    for path in ROOT.rglob("*"):
        if not path.is_file() or ".git" in path.parts:
            continue
        if path.suffix in {".pyc"} or "tests" in path.parts:
            continue
        try:
            text = path.read_text()
        except UnicodeDecodeError:
            continue
        for needle in FORBIDDEN + ATTRIBUTION:
            if needle in text:
                bad.append(f"{path}: {needle}")
    assert not bad, f"forbidden strings found: {bad}"
