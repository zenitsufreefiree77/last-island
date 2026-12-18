extends Node

signal building_created(piece_type: String)

var costs := {
    "foundation": {"wood": 8, "stone": 2},
    "wall": {"wood": 6},
    "door": {"wood": 8},
    "roof": {"wood": 5, "fiber": 3},
    "camp": {"wood": 10, "stone": 5}
}

var scenes := {
    "wall": "res://scenes/wood_wall.tscn",
    "door": "res://scenes/wood_door.tscn",
    "foundation": "res://scenes/foundation.tscn"
}

func can_build(piece_type: String) -> bool:
    if not costs.has(piece_type):
        return false

    return Inventory.has_items(costs[piece_type])

func build(piece_type: String, parent: Node3D, position: Vector3, rotation: float = 0.0) -> Node3D:
    if not can_build(piece_type):
        return null

    if not scenes.has(piece_type):
        return null

    var packed = load(scenes[piece_type]) as PackedScene
    if packed == null:
        return null

    var piece = packed.instantiate()
    parent.add_child(piece)
    piece.global_position = position
    piece.rotation.y = rotation

    for resource in costs[piece_type]:
        Inventory.remove_item(resource, costs[piece_type][resource])

    building_created.emit(piece_type)
    return piece

func get_cost(piece_type: String) -> Dictionary:
    return costs.get(piece_type, {}).duplicate(true)

func get_available_buildings() -> Array:
    return costs.keys()
