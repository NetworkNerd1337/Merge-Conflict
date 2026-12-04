"""Check every internal link in docs/wiki/ resolves to a real
page, and the Next chain is unbroken."""
import re
from pathlib import Path

WIKI = Path(__file__).resolve().parent.parent / "docs" / "wiki"

# The reading order for the Next chain. Home starts it, and the
# last page links back to Home, closing the loop.
CHAIN = [
    "Home",
    "Contents",
    "Reading-Order",
    "The-Reference-Environment",
    "Lab-00-Setup",
    "Lab-01-Branching-and-Merging",
    "Lab-02-Rebasing-and-Rewriting",
    "Lab-03-Merge-Conflicts",
    "Lab-04-Hooks-and-Automation",
    "Lab-05-Pull-Requests-and-Review",
    "Lab-06-Undoing-and-Recovery",
    "Capstone",
    "Glossary",
    "Troubleshooting",
    "Contributing",
    "Roadmap",
    "Maintaining-This-Wiki",
]

LINK_RE = re.compile(r"\[[^\]]*\]\(([^)]+)\)")


def test_wiki_pages_exist():
    missing = [name for name in CHAIN if not (WIKI / f"{name}.md").is_file()]
    assert not missing, f"missing wiki pages: {missing}"


def test_internal_links_resolve():
    broken = []
    for page in WIKI.glob("*.md"):
        text = page.read_text()
        for target in LINK_RE.findall(text):
            if target.startswith(("http://", "https://", "mailto:")):
                continue
            target = target.split("#")[0]
            if not target:
                continue
            # Wiki-style links point at a page name; other links
            # point at a path relative to the wiki directory.
            raw = WIKI / target
            if raw.suffix == "" and not raw.is_dir():
                raw = raw.with_suffix(".md")
            if not raw.exists():
                broken.append(f"{page.name}: {target}")
    assert not broken, f"broken internal links: {broken}"


def test_next_chain_unbroken():
    for i, name in enumerate(CHAIN):
        page = WIKI / f"{name}.md"
        text = page.read_text()
        nxt = CHAIN[(i + 1) % len(CHAIN)]
        assert f"({nxt})" in text, f"{name}.md has no Next link to {nxt}"
