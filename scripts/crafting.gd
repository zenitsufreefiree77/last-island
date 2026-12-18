extends Node

signal crafting_completed(item: String)

var recipes = {
    "axe": {
        "name": "Каменный топор",
        "wood": 3,
        "stone": 2,
        "fiber": 2
    },
    "iron_axe": {
        "name": "Улучшенный топор",
        "wood": 5,
        "stone": 8,
        "fiber": 3
    },
    "campfire": {
        "name": "Костёр",
        "wood": 5,
        "stone": 4
    },
    "shelter": {
        "name": "Укрытие",
        "wood": 12,
        "fiber": 8
    },
    "pickaxe": {
        "name": "Каменная кирка",
        "wood": 3,
        "stone": 4,
        "fiber": 2
    }
}

var crafted_items = {}

func craft(item: String) -> bool:
    if not recipes.has(item):
        return false

    var recipe = recipes[item]

    for resource in recipe:
        if resource == "name":
            continue
        if Inventory.get_item(resource) < recipe[resource]:
            return false

    for resource in recipe:
        if resource == "name":
            continue
        Inventory.remove_item(resource, recipe[resource])

    crafted_items[item] = crafted_items.get(item, 0) + 1
    crafting_completed.emit(item)

    return true

func get_recipes() -> Dictionary:
    return recipes.duplicate(true)

func get_crafted(item: String) -> int:
    return crafted_items.get(item, 0)
