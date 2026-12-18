extends Control

var direction := Vector2.ZERO
var touching := false
var touch_index := -1

var radius := 85.0
var knob_radius := 32.0
var knob_position := Vector2.ZERO

func _ready():
    custom_minimum_size = Vector2(190, 190)
    queue_redraw()

func _draw():
    var center = size / 2.0

    draw_circle(
        center,
        radius,
        Color(0.1, 0.15, 0.2, 0.65)
    )

    draw_arc(
        center,
        radius,
        0,
        TAU,
        64,
        Color(0.7, 0.8, 0.9, 0.9),
        3.0
    )

    draw_circle(
        center + knob_position,
        knob_radius,
        Color(0.75, 0.85, 1.0, 0.9)
    )

func _gui_input(event):
    if event is InputEventScreenTouch:
        if event.pressed and not touching:
            touching = true
            touch_index = event.index
            update_stick(event.position)

        elif not event.pressed and event.index == touch_index:
            touching = false
            touch_index = -1
            reset_stick()

    elif event is InputEventScreenDrag:
        if touching and event.index == touch_index:
            update_stick(event.position)

func update_stick(pos: Vector2):
    var center = size / 2.0
    knob_position = (pos - center).limit_length(radius)
    direction = knob_position / radius
    queue_redraw()

func reset_stick():
    direction = Vector2.ZERO
    knob_position = Vector2.ZERO
    queue_redraw()

func get_direction() -> Vector2:
    return direction
