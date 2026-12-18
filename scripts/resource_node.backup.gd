extends StaticBody3D

@export_enum("wood", "stone", "fiber", "food") var resource_type = "wood"
@export var resource_amount = 3
@export var resource_name = "Ресурс"

var collected = false

func collect():
    if collected:
        return

    if multiplayer.multiplayer_peer != null:
        if not multiplayer.is_server():
            return

    collected = true

    if multiplayer.multiplayer_peer != null:
        collect_resource.rpc(resource_type, resource_amount)
    else:
        Inventory.add_item(resource_type, resource_amount)
        queue_free()

@rpc("authority", "call_local", "reliable")
func collect_resource(item: String, amount: int):
    Inventory.add_item(item, amount)
    queue_free()
