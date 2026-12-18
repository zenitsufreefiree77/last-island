extends CharacterBody3D

@export var player_speed := 5.0
@export var sprint_speed := 7.0
@export var jump_velocity := 4.5

var gravity := 15.0
var sync_position := Vector3.ZERO
var sync_rotation := Vector3.ZERO
var camera_pivot: Node3D
var player_actions: Node
var mobile_controls: CanvasLayer
var camera_sensitivity := 0.003

var jump_requested := false
var attack_requested := false
var interact_requested := false
var build_requested := false

func create_player_actions():
    player_actions = Node.new()
    player_actions.set_script(load("res://scripts/player_actions.gd"))
    add_child(player_actions)
    player_actions.setup(self)

func _on_mobile_attack():
    if player_actions:
        player_actions.attack_action()

func _on_mobile_interact():
    if player_actions:
        player_actions.collect_action()

func _on_mobile_jump():
    if player_actions:
        player_actions.jump_action()

func _ready():
    create_player_actions()
    sync_position = global_position
    create_visual()
    create_camera()

    if is_multiplayer_authority():
        create_mobile_controls()

func create_visual():
    var visual = Node3D.new()
    visual.name = "Visual"
    visual.set_script(load("res://scripts/player_visual.gd"))
    add_child(visual)

    var collision = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.4
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)

func create_camera():
    if not is_multiplayer_authority():
        return

    camera_pivot = Node3D.new()
    camera_pivot.name = "CameraPivot"
    camera_pivot.position.y = 1.5
    add_child(camera_pivot)

    var arm = SpringArm3D.new()
    arm.spring_length = 4.0
    arm.margin = 0.2
    camera_pivot.add_child(arm)

    var camera = Camera3D.new()
    camera.current = true
    arm.add_child(camera)

func create_mobile_controls():
    mobile_controls = CanvasLayer.new()
    mobile_controls.name = "MobileControls"
    mobile_controls.set_script(load("res://scripts/mobile_controls.gd"))
    get_tree().root.add_child.call_deferred(mobile_controls)

    mobile_controls.jump_pressed.connect(_on_jump_pressed)
    mobile_controls.attack_pressed.connect(_on_attack_pressed)
    mobile_controls.interact_pressed.connect(_on_interact_pressed)
    mobile_controls.build_pressed.connect(_on_build_pressed)

func _on_jump_pressed():
    jump_requested = true

func _on_attack_pressed():
    attack_requested = true
    print("Атака!")

func _on_interact_pressed():
    interact_requested = true
    print("Взаимодействие!")

func _on_build_pressed():
    build_requested = true
    print("Режим строительства!")

func _physics_process(delta):
    if is_multiplayer_authority():
        move_local_player(delta)
    else:
        global_position = global_position.lerp(
            sync_position, minf(delta * 12.0, 1.0)
        )
        rotation.y = lerp_angle(
            rotation.y, sync_rotation.y, minf(delta * 12.0, 1.0)
        )

func move_local_player(delta):
    if not is_instance_valid(camera_pivot):
        return

    var input_direction := Vector2.ZERO

    if is_instance_valid(mobile_controls):
        input_direction = mobile_controls.get_move_direction()

    if Input.is_action_pressed("move_forward"):
        input_direction.y -= 1.0
    if Input.is_action_pressed("move_backward"):
        input_direction.y += 1.0
    if Input.is_action_pressed("move_left"):
        input_direction.x -= 1.0
    if Input.is_action_pressed("move_right"):
        input_direction.x += 1.0

    input_direction = input_direction.limit_length()

    var forward = -global_basis.z
    var right = global_basis.x
    var direction = (
        right * input_direction.x +
        forward * -input_direction.y
    ).normalized()

    var speed = sprint_speed if Input.is_key_pressed(KEY_SHIFT) else player_speed

    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif jump_requested or Input.is_key_pressed(KEY_SPACE):
        velocity.y = jump_velocity

    jump_requested = false
    move_and_slide()

    if attack_requested:
        attack_requested = false
    if interact_requested:
        interact_requested = false
    if build_requested:
        build_requested = false

func _unhandled_input(event):
    if not is_multiplayer_authority():
        return

    if event is InputEventMouseMotion:
        rotate_camera(event.relative)

    elif event is InputEventScreenDrag:
        if event.position.x > get_viewport().size.x * 0.4:
            rotate_camera(event.relative)

func rotate_camera(relative: Vector2):
    rotate_y(-relative.x * camera_sensitivity)
    camera_pivot.rotation.x = clampf(
        camera_pivot.rotation.x - relative.y * camera_sensitivity,
        -1.0, 0.7
    )

@rpc("authority", "call_remote", "unreliable")
func update_remote_state(pos: Vector3, rot: Vector3):
    sync_position = pos
    sync_rotation = rot

func _process(_delta):
    if is_multiplayer_authority() and multiplayer.multiplayer_peer != null:
        update_remote_state.rpc(global_position, rotation)


func connect_mobile_actions():
    if mobile_controls == null:
        return
    mobile_controls.attack_pressed.connect(_on_mobile_attack)
    mobile_controls.interact_pressed.connect(_on_mobile_interact)
    mobile_controls.jump_pressed.connect(_on_mobile_jump)
