extends Node3D

var spawn_points = [
    Vector3(0, 0.2, 0),
    Vector3(4, 0.2, 4)
]

var spawned_players = {}

func _ready():
    if not multiplayer.peer_connected.is_connected(_on_peer_connected):
        multiplayer.peer_connected.connect(_on_peer_connected)

    if not multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
        multiplayer.peer_disconnected.connect(_on_peer_disconnected)

    if multiplayer.is_server():
        spawn_player(1)
    elif multiplayer.multiplayer_peer != null:
        request_players.rpc_id(1)

func _on_peer_connected(id: int):
    if multiplayer.is_server():
        spawn_player(id)

@rpc("any_peer", "call_remote", "reliable")
func request_players():
    if not multiplayer.is_server():
        return

    var requester = multiplayer.get_remote_sender_id()

    for id in spawned_players:
        player_spawned.rpc_id(
            requester,
            id,
            spawned_players[id].global_position
        )

func spawn_player(id: int):
    if not multiplayer.is_server():
        return

    if spawned_players.has(id):
        return

    var position = spawn_points[spawned_players.size() % spawn_points.size()]
    player_spawned.rpc(id, position)

@rpc("authority", "call_local", "reliable")
func player_spawned(id: int, spawn_position: Vector3):
    if spawned_players.has(id):
        return

    var player = CharacterBody3D.new()
    player.name = str(id)
    player.set_script(load("res://scripts/network_player.gd"))
    player.position = spawn_position
    player.set_multiplayer_authority(id)

    add_child(player)
    spawned_players[id] = player

@rpc("authority", "call_local", "reliable")
func remove_player(id: int):
    if spawned_players.has(id):
        spawned_players[id].queue_free()
        spawned_players.erase(id)

func _on_peer_disconnected(id: int):
    if multiplayer.is_server():
        remove_player.rpc(id)
