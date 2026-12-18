extends RefCounted
class_name ItemStorage


static func transfer(
    source: IslandChest,
    destination: IslandChest,
    item_id: String,
    amount: int
) -> int:
    if source == null or destination == null:
        return 0

    if source == destination or amount <= 0:
        return 0

    var available = 0

    for slot in source.slots:
        if slot.get("item", "") == item_id:
            available += int(slot.get("amount", 0))

    var requested = mini(amount, available)

    if requested <= 0:
        return 0

    var accepted = destination.add_item(item_id, requested)

    var moved = requested - accepted

    if moved > 0:
        source.remove_item(item_id, moved)

    return moved


static func count_items(storage: IslandChest, item_id: String) -> int:
    if storage == null:
        return 0

    var total = 0

    for slot in storage.slots:
        if slot.get("item", "") == item_id:
            total += int(slot.get("amount", 0))

    return total
