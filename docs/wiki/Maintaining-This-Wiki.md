# Maintaining This Wiki

These pages live in the repository under
`docs/wiki/` and are published to the GitHub
wiki automatically on every push to `main` by
`.github/workflows/wiki.yml`.

## The rule

Never edit pages in the wiki editor. The next
publish overwrites them. To change a page, edit
the file in the repo and open a pull request.

## How publishing works

1. You push to `main` (or the workflow is
   dispatched by hand).
2. The workflow clones the wiki's git
   repository, syncs `docs/wiki/` into it with
   `rsync --delete`, commits, and pushes.
3. The wiki shows the new pages.

## First run

The wiki's git repository does not exist until
the first page is created in the Wiki tab on
GitHub. If the clone step fails, create any
first page in the Wiki tab and re-run the
workflow.

## Page conventions

- One file per page, named exactly as the page
  title with dashes (`Lab-00-Setup.md`).
- `_Footer.md` and `_Sidebar.md` are special
  GitHub wiki pages, not part of the reading
  order.
- Every content page ends with a Next link, and
  the chain closes: the last page links back to
  [Home](Home).
- Internal links use wiki page names
  (`[Lab 00](Lab-00-Setup)`); links to full lab
  READMEs use GitHub blob URLs.
- Mermaid diagrams use the terminal palette:
  charcoal `#1A1A1A`, terminal green
  `#4ADE80` / `#22C55E`, bronze `#C9A86A`,
  blue `#38BDF8`.

Next: [Home](Home)
