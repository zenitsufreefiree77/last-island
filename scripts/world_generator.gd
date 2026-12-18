extends Node3D

const ISLAND_RADIUS = 35.0
const RINGS = 24
const SEGMENTS = 64

var rng = RandomNumberGenerator.new()

func _ready():
    rng.randomize()
    generate_ocean()
    generate_island()
    generate_forest()
    generate_rocks()

func terrain_height(t: float) -> float:
    return 7.0 * (1.0 - t * t) - 1.2 * t

func generate_ocean():
    var ocean = MeshInstance3D.new()
    var mesh = PlaneMesh.new()
    mesh.size = Vector2(500, 500)
    ocean.mesh = mesh
    ocean.position.y = -1.8

    var material = StandardMaterial3D.new()
    material.albedo_color = Color(0.015, 0.22, 0.38)
    material.roughness = 0.25
    material.metallic = 0.15
    ocean.material_override = material
    add_child(ocean)

func generate_island():
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)

    var center = Vector3(0, terrain_height(0), 0)

    for segment in range(SEGMENTS):
        var a = TAU * segment / SEGMENTS
        var b = TAU * (segment + 1) / SEGMENTS

        var p1 = Vector3(cos(a) * ISLAND_RADIUS / RINGS,
            terrain_height(1.0 / RINGS),
            sin(a) * ISLAND_RADIUS / RINGS)

        var p2 = Vector3(cos(b) * ISLAND_RADIUS / RINGS,
            terrain_height(1.0 / RINGS),
            sin(b) * ISLAND_RADIUS / RINGS)

        st.add_vertex(center)
        st.add_vertex(p1)
        st.add_vertex(p2)

    for ring in range(1, RINGS):
        for segment in range(SEGMENTS):
            var a = TAU * segment / SEGMENTS
            var b = TAU * (segment + 1) / SEGMENTS

            var r1 = float(ring) / RINGS
            var r2 = float(ring + 1) / RINGS

            var p1 = Vector3(cos(a) * ISLAND_RADIUS * r1,
                terrain_height(r1), sin(a) * ISLAND_RADIUS * r1)
            var p2 = Vector3(cos(b) * ISLAND_RADIUS * r1,
                terrain_height(r1), sin(b) * ISLAND_RADIUS * r1)
            var p3 = Vector3(cos(a) * ISLAND_RADIUS * r2,
                terrain_height(r2), sin(a) * ISLAND_RADIUS * r2)
            var p4 = Vector3(cos(b) * ISLAND_RADIUS * r2,
                terrain_height(r2), sin(b) * ISLAND_RADIUS * r2)

            st.add_vertex(p1)
            st.add_vertex(p3)
            st.add_vertex(p2)

            st.add_vertex(p2)
            st.add_vertex(p3)
            st.add_vertex(p4)

    st.generate_normals()

    var terrain = MeshInstance3D.new()
    terrain.mesh = st.commit()

    var material = StandardMaterial3D.new()
    material.albedo_color = Color(0.19, 0.39, 0.13)
    material.roughness = 1.0
    terrain.material_override = material

    add_child(terrain)
    terrain.create_trimesh_collision()

func make_tree(x: float, z: float):
    var distance = Vector2(x, z).length() / ISLAND_RADIUS
    var y = terrain_height(distance)

    var tree = Node3D.new()
    tree.position = Vector3(x, y, z)
    add_child(tree)

    var trunk = MeshInstance3D.new()
    var trunk_mesh = CylinderMesh.new()
    trunk_mesh.top_radius = 0.18
    trunk_mesh.bottom_radius = 0.35
    trunk_mesh.height = 4.0
    trunk.mesh = trunk_mesh
    trunk.position.y = 2.0

    var bark = StandardMaterial3D.new()
    bark.albedo_color = Color(0.30, 0.16, 0.07)
    trunk.material_override = bark
    tree.add_child(trunk)

    for i in range(3):
        var leaves = MeshInstance3D.new()
        var crown = SphereMesh.new()
        crown.radius = 2.0
        crown.height = 3.0
        leaves.mesh = crown
        leaves.position = Vector3(
            rng.randf_range(-0.7, 0.7),
            3.7 + i * 0.5,
            rng.randf_range(-0.7, 0.7)
        )

        var green = StandardMaterial3D.new()
        green.albedo_color = Color(0.04, 0.30 + rng.randf() * 0.15, 0.08)
        leaves.material_override = green
        tree.add_child(leaves)

func generate_forest():
    for i in range(55):
        var angle = rng.randf_range(0, TAU)
        var distance = rng.randf_range(12, 27)

        make_tree(
            cos(angle) * distance,
            sin(angle) * distance
        )

func generate_rocks():
    for i in range(25):
        var angle = rng.randf_range(0, TAU)
        var distance = rng.randf_range(8, 31)
        var x = cos(angle) * distance
        var z = sin(angle) * distance
        var y = terrain_height(distance / ISLAND_RADIUS)

        var rock = MeshInstance3D.new()
        var mesh = SphereMesh.new()
        mesh.radius = rng.randf_range(0.5, 1.2)
        mesh.height = 1.5
        rock.mesh = mesh
        rock.position = Vector3(x, y + 0.4, z)
        rock.scale = Vector3(1.4, 0.7, 1.2)

        var material = StandardMaterial3D.new()
        material.albedo_color = Color(0.35, 0.36, 0.34)
        rock.material_override = material
        add_child(rock)
