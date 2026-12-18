extends CharacterBody3D

@export var move_speed = 4.0
@export var sprint_speed = 7.0
@export var jump_velocity = 4.5
@export var sensitivity = 0.003

var gravity = 9.8
var move_input = Vector2.ZERO
var sprinting = false

@onready var camera = $Camera3D

func _ready():
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta):
    if not is_on_floor():
        velocity.y -= gravity * delta

    var direction = (transform.basis * Vector3(
        move_input.x, 0, move_input.y
    )).normalized()

    var speed = sprint_speed if sprinting else move_speed

    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

    move_and_slide()

func _unhandled_input(event):
    if event is InputEventMouseMotion:
        rotate_y(-event.relative.x * sensitivity)
        camera.rotate_x(-event.relative.y * sensitivity)
        camera.rotation.x = clamp(camera.rotation.x, -1.4, 1.4)

func set_movement(value):
    move_input = value

func jump():
    if is_on_floor():
        velocity.y = jump_velocity

func set_sprint(value):
    sprinting = value
