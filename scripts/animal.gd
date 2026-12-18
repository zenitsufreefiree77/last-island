extends CharacterBody3D

@export var animal_name = "Deer"
@export var movement_speed = 2.0
@export var flee_distance = 9.0

var target_direction = Vector3.ZERO
var change_direction_timer = 0.0
var player: Node3D

func _ready():
    choose_direction()

func _physics_process(delta):
    change_direction_timer -= delta

    if change_direction_timer <= 0:
        choose_direction()

    if is_instance_valid(player):
        var distance = global_position.distance_to(player.global_position)

        if distance < flee_distance:
            target_direction = (
                global_position - player.global_position
            ).normalized()

    velocity.x = target_direction.x * movement_speed
    velocity.z = target_direction.z * movement_speed

    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = 0

    move_and_slide()

func choose_direction():
    var angle = randf() * TAU

    target_direction = Vector3(
        cos(angle), 0, sin(angle)
    )

    change_direction_timer = randf_range(2.0, 5.0)
