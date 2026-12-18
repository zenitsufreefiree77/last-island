extends Node

signal inventory_changed

var items := {
    "wood": 0,
    "stone": 0,
    "fiber": 0,
    "food": 0,
    "water": 0
}

func add_item(item: String, amount: int = 1):
    if not items.has(item) or amount <= 0:
        return
    items[item] += amount
    inventory_changed.emit()

func remove_item(item: String, amount: int = 1) -> bool:
    if not items.has(item) or amount <= 0:
        return false
    if items[item] < amount:
        return false
    items[item] -= amount
    inventory_changed.emit()
    return true

func get_item_count(item: String) -> int:
    return items.get(item, 0)

func has_item(item: String, amount: int = 1) -> bool:
    return get_item_count(item) >= amount

func clear_inventory():
    for item in items:
        items[item] = 0
    inventory_changed.emit()
