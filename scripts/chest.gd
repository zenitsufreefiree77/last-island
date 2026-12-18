extends StaticBody3D

signal chest_changed

@export var max_slots := 20
@export var chest_id := ""

var items: Dictionary = {}

func _ready():
    add_to_group("chests")

    if chest_id.is_empty():
        chest_id = "chest_" + str(
            roundi(global_position.x * 100)
        ) + "_" + str(
            roundi(global_position.z * 100)
        )

func can_store(item: String, amount: int = 1) -> bool:
    if amount <= 0 or not Inventory.items.has(item):
        return false

    if items.has(item):
        return true

    return items.size() < max_slots

func store_item(item: String, amount: int = 1) -> bool:
    if not can_store(item, amount):
        return false

    if not Inventory.remove_item(item, amount):
        return false

    items[item] = int(items.get(item, 0)) + amount
    chest_changed.emit()
    return true

func take_item(item: String, amount: int = 1) -> bool:
    if amount <= 0 or int(items.get(item, 0)) < amount:
        return false

    if not Inventory.items.has(item):
        return false

    items[item] -= amount

    if items[item] <= 0:
        items.erase(item)

    Inventory.add_item(item, amount)
    chest_changed.emit()
    return true

func get_contents() -> Dictionary:
    return items.duplicate(true)

func get_item_count(item: String) -> int:
    return int(items.get(item, 0))

func clear_chest() -> void:
    items.clear()
    chest_changed.emit()
