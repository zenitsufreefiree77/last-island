extends Node3D

@export var tree_count := 12
@export var rock_count := 10
@export var bush_count := 14
@export var island_radius := 13.0

func _ready():
    randomize()
    spawn_trees()
    spawn_rocks()
    spawn_bushes()

func random_position() -> Vector3:
    var angle = randf_range(0.0, TAU)
    var radius = sqrt(randf()) * island_radius
    return Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)

func spawn_trees():
    for i in range(tree_count):
        var tree = create_resource("wood", 5, 4)
        tree.position = random_position()

        var trunk = MeshInstance3D.new()
        var trunk_mesh = CylinderMesh.new()
        trunk_mesh.top_radius = 0.22
        trunk_mesh.bottom_radius = 0.35
        trunk_mesh.height = 2.4
        trunk.mesh = trunk_mesh
        trunk.position.y = 1.2
        tree.add_child(trunk)

        var leaves = MeshInstance3D.new()
        var leaves_mesh = SphereMesh.new()
        leaves_mesh.radius = 1.1
        leaves_mesh.height = 2.0
        leaves.mesh = leaves_mesh
        leaves.position.y = 2.8
        tree.add_child(leaves)

func spawn_rocks():
    for i in range(rock_count):
        var rock = create_resource("stone", 4, 3)
        rock.position = random_position()

        var mesh = MeshInstance3D.new()
        var sphere = SphereMesh.new()
        sphere.radius = 0.8
        sphere.height = 1.2
        mesh.mesh = sphere
        mesh.position.y = 0.6
        rock.add_child(mesh)

func spawn_bushes():
    for i in range(bush_count):
        var bush = create_resource("fiber", 3, 2)
        bush.position = random_position()

        var mesh = MeshInstance3D.new()
        var sphere = SphereMesh.new()
        sphere.radius = 0.55
        sphere.height = 0.7
        mesh.mesh = sphere
        mesh.position.y = 0.35
        bush.add_child(mesh)

func create_resource(type: String, amount: int, hits: int) -> StaticBody3D:
    var body = StaticBody3D.new()
    body.set_script(load("res://scripts/resource_node.gd"))
    body.resource_type = type
    body.resource_amount = amount
    body.hits_required = hits

    var collision = CollisionShape3D.new()
    var shape = SphereShape3D.new()
    shape.radius = 0.9
    collision.shape = shape
    collision.position.y = 0.8
    body.add_child(collision)

    add_child(body)
    return body
