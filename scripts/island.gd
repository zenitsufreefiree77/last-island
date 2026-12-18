extends Node3D

func _ready():
    create_water()
    create_island()
    create_palms()
    create_rocks()
    create_resource_world()
    create_sun()
    create_camera()
    create_survival_hud()
    create_character_selection()

func make_material(color: Color):
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    return mat

func add_mesh(mesh, pos, scale, material):
    var obj = MeshInstance3D.new()
    obj.mesh = mesh
    obj.position = pos
    obj.scale = scale
    obj.material_override = material
    add_child(obj)
    return obj

func create_water():
    var mesh = PlaneMesh.new()
    mesh.size = Vector2(120, 120)
    add_mesh(mesh, Vector3(0, -2.2, 0), Vector3.ONE,
        make_material(Color(0.015, 0.25, 0.48)))

func create_island():
    var mesh = SphereMesh.new()
    mesh.radius = 8
    mesh.height = 3
    add_mesh(mesh, Vector3(0, -1.5, 0),
        Vector3(1, 1, 1),
        make_material(Color(0.76, 0.59, 0.34)))

    var ground = StaticBody3D.new()
    ground.name = "IslandCollision"
    ground.position = Vector3(0, -1.5, 0)

    var shape = CollisionShape3D.new()
    var cylinder = CylinderShape3D.new()
    cylinder.radius = 8.0
    cylinder.height = 3.0
    shape.shape = cylinder

    ground.add_child(shape)
    add_child(ground)

func create_palms():
    for i in range(7):
        var angle = i * TAU / 7.0
        var x = cos(angle) * 5.0
        var z = sin(angle) * 5.0

        var trunk = CylinderMesh.new()
        trunk.top_radius = 0.12
        trunk.bottom_radius = 0.22
        trunk.height = 3.5

        add_mesh(trunk, Vector3(x, 1.5, z),
            Vector3.ONE,
            make_material(Color(0.38, 0.20, 0.09)))

        for j in range(6):
            var leaf = CylinderMesh.new()
            leaf.top_radius = 0.015
            leaf.bottom_radius = 0.12
            leaf.height = 2.5

            var branch = add_mesh(
                leaf,
                Vector3(x, 3.25, z),
                Vector3.ONE,
                make_material(Color(0.12, 0.38, 0.12))
            )

            branch.rotation.z = cos(j * TAU / 6.0) * 0.9
            branch.rotation.x = sin(j * TAU / 6.0) * 0.9

func create_rocks():
    for i in range(10):
        var angle = i * TAU / 10.0
        var rock = SphereMesh.new()
        rock.radius = 0.7
        rock.height = 1.0

        add_mesh(
            rock,
            Vector3(cos(angle) * 6.5, -0.1, sin(angle) * 6.5),
            Vector3(1.2, 0.8, 1.0),
            make_material(Color(0.35, 0.34, 0.31))
        )

func create_sun():
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, -30, 0)
    sun.light_energy = 1.4
    add_child(sun)

func create_camera():
    var camera = Camera3D.new()
    camera.position = Vector3(0, 12, 22)
    camera.look_at(Vector3(0, 0, 0))
    camera.current = true
    add_child(camera)

var selected_character = ""
var selection_ui

func create_character_selection():
    var layer = CanvasLayer.new()
    add_child(layer)

    selection_ui = Control.new()
    selection_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(selection_ui)

    var panel = ColorRect.new()
    panel.color = Color(0.02, 0.05, 0.09, 0.88)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    selection_ui.add_child(panel)

    var title = Label.new()
    title.text = "LAST ISLAND"
    title.position = Vector2(0, 80)
    title.size = Vector2(1280, 80)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 48)
    selection_ui.add_child(title)

    var subtitle = Label.new()
    subtitle.text = "ВЫБЕРИ СВОЕГО ПЕРСОНАЖА"
    subtitle.position = Vector2(0, 190)
    subtitle.size = Vector2(1280, 50)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 24)
    selection_ui.add_child(subtitle)

    var boy = Button.new()
    boy.text = "МАЛЬЧИК"
    boy.position = Vector2(250, 310)
    boy.size = Vector2(300, 100)
    boy.add_theme_font_size_override("font_size", 28)
    selection_ui.add_child(boy)
    boy.pressed.connect(func(): select_character("boy"))

    var girl = Button.new()
    girl.text = "ДЕВУШКА"
    girl.position = Vector2(730, 310)
    girl.size = Vector2(300, 100)
    girl.add_theme_font_size_override("font_size", 28)
    selection_ui.add_child(girl)
    girl.pressed.connect(func(): select_character("girl"))

    var status = Label.new()
    status.name = "Status"
    status.text = "Сначала выбери персонажа"
    status.position = Vector2(0, 455)
    status.size = Vector2(1280, 50)
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status.add_theme_font_size_override("font_size", 22)
    selection_ui.add_child(status)

    var start = Button.new()
    start.name = "Start"
    start.text = "НАЧАТЬ ИГРУ"
    start.position = Vector2(440, 540)
    start.size = Vector2(400, 85)
    start.disabled = true
    selection_ui.add_child(start)
    start.pressed.connect(start_game)

func select_character(character):
    selected_character = character

    var config = ConfigFile.new()
    config.set_value("player", "character", character)
    config.save("user://player.cfg")

    var status = selection_ui.get_node("Status")
    status.text = "Выбран персонаж: " + character

    selection_ui.get_node("Start").disabled = false

    create_character_model(character)

func create_character_model(character):
    var old = get_node_or_null("SelectedPlayer")
    if old:
        old.queue_free()

    var player = CharacterBody3D.new()
    player.name = "SelectedPlayer"
    player.add_to_group("player")
    player.position = Vector3(0, 0.1, 0)
    player.set_script(load("res://scripts/player.gd"))
    add_child(player)

    var collision = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.4
    capsule.height = 1.8
    collision.shape = capsule
    player.add_child(collision)

    var camera = Camera3D.new()
    camera.name = "Camera3D"
    camera.position = Vector3(0, 1.55, 0)
    camera.current = true
    player.add_child(camera)

    var config = ConfigFile.new()
    config.set_value("player", "character", character)
    config.save("user://player.cfg")

func start_game():
    selection_ui.hide()
    create_multiplayer_menu()

var lobby_ui
var spawn_manager
var chat_layer

func create_multiplayer_menu():
    lobby_ui = Control.new()
    lobby_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    selection_ui.add_child(lobby_ui)

    var panel = ColorRect.new()
    panel.color = Color(0.025, 0.045, 0.08, 0.96)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    lobby_ui.add_child(panel)

    var title = Label.new()
    title.text = "LAST ISLAND - CO-OP"
    title.position = Vector2(0, 100)
    title.size = Vector2(1280, 70)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 38)
    lobby_ui.add_child(title)

    var host = Button.new()
    host.text = "СОЗДАТЬ КОМНАТУ"
    host.position = Vector2(390, 230)
    host.size = Vector2(500, 90)
    lobby_ui.add_child(host)
    host.pressed.connect(func():
        host.disabled = true
        join.disabled = true
        set_lobby_status("Создаём комнату...")
        NetworkManager.host_game()
    )

    var address = LineEdit.new()
    address.name = "Address"
    address.placeholder_text = "IP-адрес хоста"
    address.position = Vector2(390, 360)
    address.size = Vector2(500, 65)
    lobby_ui.add_child(address)

    var join = Button.new()
    join.text = "ПОДКЛЮЧИТЬСЯ"
    join.position = Vector2(390, 455)
    join.size = Vector2(500, 85)
    lobby_ui.add_child(join)
    join.pressed.connect(func():
        var ip = address.text.strip_edges()
        if ip != "":
            host.disabled = true
            join.disabled = true
            set_lobby_status("Подключаемся к комнате...")
            NetworkManager.join_game(ip)
        else:
            set_lobby_status("Введите IP-адрес")
    )

    var status = Label.new()
    status.name = "Status"
    status.text = "Выбери способ подключения"
    status.position = Vector2(100, 590)
    status.size = Vector2(1080, 60)
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lobby_ui.add_child(status)

    NetworkManager.status_changed.connect(set_lobby_status)

func set_lobby_status(message):
    if is_instance_valid(lobby_ui):
        var status = lobby_ui.get_node_or_null("Status")
        if status:
            status.text = message

    if message.begins_with("Комната создана") or message == "Успешное подключение к комнате!":
        if is_instance_valid(lobby_ui):
            lobby_ui.hide()
        start_multiplayer_world()

func start_multiplayer_world():
    if spawn_manager != null and is_instance_valid(spawn_manager):
        return

    spawn_manager = Node3D.new()
    spawn_manager.name = "SpawnManager"
    spawn_manager.set_script(load("res://scripts/spawn_manager.gd"))
    add_child(spawn_manager)
    create_online_chat()

func create_online_chat():
    if chat_layer != null and is_instance_valid(chat_layer):
        return

    var chat_scene = load("res://scripts/chat.tscn")
    chat_layer = CanvasLayer.new()
    chat_layer.name = "ChatLayer"
    get_tree().root.add_child(chat_layer)

    var chat = chat_scene.instantiate()
    chat.name = "Chat"
    chat.player_name = PlayerIdentity.player_name
    chat_layer.add_child(chat)


func create_resource_world():
    var spawner = Node3D.new()
    spawner.name = "ResourceSpawner"
    spawner.set_script(load("res://scripts/resource_spawner.gd"))
    add_child(spawner)

func create_survival_hud():
    var hud = CanvasLayer.new()
    hud.name = "SurvivalHUD"
    hud.set_script(load("res://scripts/survival_hud.gd"))
    get_tree().root.add_child(hud)
