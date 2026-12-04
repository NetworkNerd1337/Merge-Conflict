# Trailhead

A tiny packing-list command line tool. It is the
starter project for the Merge Conflict lab series —
small on purpose, so Git is the hard part, not the
code.

Trailhead is a packing-list CLI.

## Usage

```bash
python3 app.py add tent
python3 app.py add stove
python3 app.py list
python3 app.py remove tent
```

Items live in `trailhead.json` in the current
directory (use `--store` to pick another file).

## Tests

```bash
python3 -m pytest -q test_app.py
```
