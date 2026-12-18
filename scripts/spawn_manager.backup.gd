extends Node3D

@export var player_scene: PackedScene

var spawn_points = [
    Vector3(0, 2, 0),
    Vector3(5, 2, 5),
    Vector3(-5, 2, -5),
    Vector3(5, 2, -5)
]

var spawned_players = {}

func _ready():
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func start_spawning():
    if multiplayer.is_server():
        spawn_player(1)

func _on_peer_connected(id: int):
    if multiplayer.is_server():
        spawn_player(id)

func _on_peer_disconnected(id: int):
    if multiplayer.is_server():
        remove_player.rpc(id)

func spawn_player(id: int):
    if not multiplayer.is_server():
        return

    if spawned_players.has(id):
        return

    var player = player_scene.instantiate()
    player.name = str(id)

    var index = spawned_players.size() % spawn_points.size()
    player.position = spawn_points[index]

    player.set_multiplayer_authority(id)
    spawned_players[id] = player

    add_child(player)
    player_spawned.rpc(id, spawn_points[index])

@rpc("authority", "call_local", "reliable")
func player_spawned(id: int, position: Vector3):
    if spawned_players.has(id):
        return

    var player = player_scene.instantiate()
    player.name = str(id)
    player.position = position
    player.set_multiplayer_authority(id)

    spawned_players[id] = player
    add_child(player)

@rpc("authority", "call_local", "reliable")
func remove_player(id: int):
    if spawned_players.has(id):
        spawned_players[id].queue_free()
        spawned_players.erase(id)
