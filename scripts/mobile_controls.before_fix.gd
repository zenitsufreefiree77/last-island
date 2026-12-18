extends CanvasLayer

signal jump_pressed
signal attack_pressed
signal interact_pressed
signal build_pressed

var joystick: Control

func _ready():
    joystick = Control.new()
    joystick.set_script(load("res://scripts/mobile_joystick.gd"))
    joystick.position = Vector2(40, 550)
    joystick.size = Vector2(190, 190)
    add_child(joystick)

    create_button("ПРЫЖОК", Vector2(-180, -250), jump_pressed.emit)
    create_button("РУБИТЬ", Vector2(-180, -160), attack_pressed.emit)
    create_button("СОБРАТЬ", Vector2(-180, -70), interact_pressed.emit)
    create_button("СТРОИТЬ", Vector2(-300, -70), build_pressed.emit)

func create_button(title: String, offset: Vector2, callback: Callable):
    var button = Button.new()
    button.text = title
    button.custom_minimum_size = Vector2(120, 70)
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x
    button.offset_right = offset.x + 120
    button.offset_top = offset.y
    button.offset_bottom = offset.y + 70
    add_child(button)

    button.pressed.connect(callback)

func get_move_direction() -> Vector2:
    return joystick.get_direction()
