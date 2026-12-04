"""Trailhead — a tiny packing-list command line tool.

The app is deliberately small: Git is the hard part
here, not the code. Three commands — add, list,
remove — and items live in a JSON file (default
trailhead.json in the current directory).
"""
import argparse
import json
import os
import sys

CAPACITY = 10
DEFAULT_STORE = "trailhead.json"


def load_items(store):
    if not os.path.exists(store):
        return []
    with open(store, encoding="utf-8") as f:
        return json.load(f)


def save_items(store, items):
    with open(store, "w", encoding="utf-8") as f:
        json.dump(items, f, indent=2)


def add_item(store, name):
    items = load_items(store)
    if name in [i["name"] for i in items]:
        print(f"{name} is already packed.")
        return False
    items.append({"name": name})
    save_items(store, items)
    print(f"Packed {name}.")
    return True


def remove_item(store, name):
    items = load_items(store)
    for item in items:
        if item["name"] == name:
            items.remove(item)
            save_items(store, items)
            print(f"Removed {name}.")
            return True
    print(f"{name} is not in the pack.")
    return False


def list_items(store):
    items = load_items(store)
    for item in items:
        print(item["name"])
    return items


def main(argv=None):
    parser = argparse.ArgumentParser(prog="trailhead")
    parser.add_argument("--store", default=DEFAULT_STORE)
    sub = parser.add_subparsers(dest="command", required=True)
    add_p = sub.add_parser("add", help="pack an item")
    add_p.add_argument("name")
    sub.add_parser("list", help="show packed items")
    remove_p = sub.add_parser("remove", help="unpack an item")
    remove_p.add_argument("name")
    args = parser.parse_args(argv)
    if args.command == "add":
        return 0 if add_item(args.store, args.name) else 1
    if args.command == "remove":
        return 0 if remove_item(args.store, args.name) else 1
    list_items(args.store)
    return 0


if __name__ == "__main__":
    sys.exit(main())
