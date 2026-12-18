extends Node

signal time_changed(hour: float, is_day: bool)

const DAY_LENGTH = 900.0

var world_time = 8.0
var time_speed = 24.0 / DAY_LENGTH
var is_day = true

func _process(delta):
    world_time += delta * time_speed

    if world_time >= 24.0:
        world_time -= 24.0

    var daylight = world_time >= 6.0 and world_time < 18.0

    if daylight != is_day:
        is_day = daylight

    time_changed.emit(world_time, is_day)

func get_time_string() -> String:
    var hour = int(world_time)
    var minute = int((world_time - hour) * 60)

    return "%02d:%02d" % [hour, minute]

func get_daylight() -> float:
    return clampf(
        (sin((world_time - 6.0) / 12.0 * PI) + 1.0) / 2.0,
        0.0,
        1.0
    )
