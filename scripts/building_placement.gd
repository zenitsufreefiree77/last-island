extends Node3D

var selected_piece := "wall"
var placement_distance := 3.0
var rotation_step := PI / 2.0

func select_piece(piece_type: String):
    selected_piece = piece_type

func rotate_piece():
    rotation.y += rotation_step

func get_placement_position(player: Node3D) -> Vector3:
    var forward = -player.global_transform.basis.z
    var point = player.global_position + forward * placement_distance
    point.y = player.global_position.y
    return Vector3(round(point.x), point.y, round(point.z))

func place_piece(player: Node3D) -> Node3D:
    if not multiplayer.is_server():
        return null

    var position = get_placement_position(player)
    return Building.build(selected_piece, get_tree().current_scene, position, rotation.y)
