extends CanvasLayer

signal jump_pressed
signal attack_pressed
signal interact_pressed
signal build_pressed

var joystick: Control

func _ready():
    create_joystick()
    create_action_buttons()

func create_joystick():
    joystick = Control.new()
    joystick.name = "MovementJoystick"
    joystick.set_script(load("res://scripts/mobile_joystick.gd"))
    joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    joystick.offset_left = 35
    joystick.offset_top = -225
    joystick.offset_right = 225
    joystick.offset_bottom = -35
    joystick.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(joystick)

func create_action_buttons():
    create_button("ПРЫЖОК", Vector2(-150, -250), jump_pressed.emit)
    create_button("АТАКА", Vector2(-150, -165), attack_pressed.emit)
    create_button("СОБРАТЬ", Vector2(-150, -80), interact_pressed.emit)
    create_button("СТРОИТЬ", Vector2(-285, -80), build_pressed.emit)

func create_button(title: String, offset: Vector2, callback: Callable):
    var button = Button.new()
    button.text = title
    button.custom_minimum_size = Vector2(115, 65)
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x
    button.offset_right = offset.x + 115
    button.offset_top = offset.y
    button.offset_bottom = offset.y + 65
    button.add_theme_font_size_override("font_size", 17)
    add_child(button)
    button.pressed.connect(callback)

func get_move_direction() -> Vector2:
    if is_instance_valid(joystick):
        return joystick.get_direction()
    return Vector2.ZERO
