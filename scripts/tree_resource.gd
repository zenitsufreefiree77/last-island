extends StaticBody3D

signal tree_destroyed

@export var max_health = 5
@export var wood_reward = 5

var health = 5
var destroyed = false

func _ready():
    health = max_health

func chop(damage: int = 1):
    if destroyed:
        return

    health -= damage

    if health <= 0:
        destroy_tree()

func destroy_tree():
    destroyed = true
    tree_destroyed.emit()

    if multiplayer.multiplayer_peer != null:
        if multiplayer.is_server():
            Inventory.add_item("wood", wood_reward)
    else:
        Inventory.add_item("wood", wood_reward)

    queue_free()
