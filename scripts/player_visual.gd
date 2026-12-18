extends Node3D

var body: MeshInstance3D
var head: MeshInstance3D
var arm_left: Node3D
var arm_right: Node3D
var leg_left: Node3D
var leg_right: Node3D

var animation_state := "idle"
var animation_time := 0.0
var chopping := false
var chop_time := 0.0

func _ready():
	create_player_model()

func make_part(parent: Node3D, mesh: Mesh, pos: Vector3):
	var part = MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	parent.add_child(part)
	return part

func create_player_model():
	var skin = StandardMaterial3D.new()
	skin.albedo_color = Color(0.78, 0.57, 0.39)

	var clothes = StandardMaterial3D.new()
	clothes.albedo_color = Color(0.12, 0.28, 0.22)

	var pants = StandardMaterial3D.new()
	pants.albedo_color = Color(0.16, 0.18, 0.22)

	var torso = CapsuleMesh.new()
	torso.radius = 0.32
	torso.height = 1.0
	body = make_part(self, torso, Vector3(0, 1.35, 0))
	body.material_override = clothes

	var head_mesh = SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head = make_part(self, head_mesh, Vector3(0, 2.08, 0))
	head.material_override = skin

	arm_left = Node3D.new()
	arm_left.position = Vector3(-0.42, 1.68, 0)
	add_child(arm_left)

	arm_right = Node3D.new()
	arm_right.position = Vector3(0.42, 1.68, 0)
	add_child(arm_right)

	var arm_mesh = CapsuleMesh.new()
	arm_mesh.radius = 0.12
	arm_mesh.height = 0.68

	var left_arm = make_part(arm_left, arm_mesh, Vector3(0, -0.28, 0))
	left_arm.material_override = skin
	var right_arm = make_part(arm_right, arm_mesh, Vector3(0, -0.28, 0))
	right_arm.material_override = skin

	leg_left = Node3D.new()
	leg_left.position = Vector3(-0.17, 0.88, 0)
	add_child(leg_left)

	leg_right = Node3D.new()
	leg_right.position = Vector3(0.17, 0.88, 0)
	add_child(leg_right)

	var leg_mesh = CapsuleMesh.new()
	leg_mesh.radius = 0.14
	leg_mesh.height = 0.78

	var left_leg = make_part(leg_left, leg_mesh, Vector3(0, -0.35, 0))
	left_leg.material_override = pants
	var right_leg = make_part(leg_right, leg_mesh, Vector3(0, -0.35, 0))
	right_leg.material_override = pants

func _process(delta):
	animation_time += delta

	var player = get_parent()
	if player is CharacterBody3D:
		var speed = Vector2(player.velocity.x, player.velocity.z).length()
		if player.velocity.y > 2.0:
			animation_state = "jump"
		elif speed > 5.0:
			animation_state = "run"
		elif speed > 0.2:
			animation_state = "walk"
		else:
			animation_state = "idle"

	if chopping:
		chop_time += delta
		arm_right.rotation.x = -2.0 * sin(min(chop_time / 0.35, 1.0) * PI)
		if chop_time >= 0.35:
			chopping = false
			chop_time = 0.0
	else:
		animate_body()

func animate_body():
	var wave = sin(animation_time * 8.0)

	match animation_state:
		"idle":
			arm_left.rotation.x = 0.0
			arm_right.rotation.x = 0.0
			leg_left.rotation.x = 0.0
			leg_right.rotation.x = 0.0
			position.y = sin(animation_time * 2.0) * 0.025

		"walk":
			arm_left.rotation.x = wave * 0.45
			arm_right.rotation.x = -wave * 0.45
			leg_left.rotation.x = -wave * 0.55
			leg_right.rotation.x = wave * 0.55
			position.y = abs(wave) * 0.04

		"run":
			arm_left.rotation.x = wave * 0.8
			arm_right.rotation.x = -wave * 0.8
			leg_left.rotation.x = -wave * 0.85
			leg_right.rotation.x = wave * 0.85
			position.y = abs(wave) * 0.08

		"jump":
			arm_left.rotation.x = -0.8
			arm_right.rotation.x = -0.8
			leg_left.rotation.x = 0.3
			leg_right.rotation.x = -0.3

func play_chop():
	chopping = true
	chop_time = 0.0
