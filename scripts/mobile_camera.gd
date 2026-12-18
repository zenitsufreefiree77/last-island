extends Node

@export var sensitivity = 0.003

var camera_rotation = Vector2.ZERO
var active_touch = -1

func _unhandled_input(event):
    if event is InputEventScreenDrag:
        if event.index == active_touch:
            camera_rotation.x -= event.relative.y * sensitivity
            camera_rotation.y -= event.relative.x * sensitivity

            camera_rotation.x = clampf(
                camera_rotation.x,
                -1.4,
                1.4
            )

func get_rotation() -> Vector2:
    return camera_rotation
