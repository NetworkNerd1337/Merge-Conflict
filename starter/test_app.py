"""Tests for the trailhead packing-list CLI."""
from app import add_item, list_items, remove_item


def test_add_then_list(tmp_path):
    store = str(tmp_path / "pack.json")
    assert add_item(store, "tent") is True
    assert [i["name"] for i in list_items(store)] == ["tent"]


def test_add_duplicate_is_refused(tmp_path):
    store = str(tmp_path / "pack.json")
    assert add_item(store, "tent") is True
    assert add_item(store, "tent") is False
    assert [i["name"] for i in list_items(store)] == ["tent"]


def test_remove_item(tmp_path):
    store = str(tmp_path / "pack.json")
    add_item(store, "tent")
    add_item(store, "stove")
    assert remove_item(store, "tent") is True
    assert [i["name"] for i in list_items(store)] == ["stove"]


def test_remove_missing_item(tmp_path):
    store = str(tmp_path / "pack.json")
    add_item(store, "tent")
    assert remove_item(store, "stove") is False
    assert [i["name"] for i in list_items(store)] == ["tent"]
