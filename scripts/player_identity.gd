extends Node

var player_name = "Выживший"
var players = {}

func set_player_name(new_name: String):
    player_name = new_name.strip_edges()
    if player_name.is_empty():
        player_name = "Выживший"

func register_player(id: int, nickname: String):
    players[id] = nickname

func remove_player(id: int):
    players.erase(id)

func get_player_name(id: int) -> String:
    return players.get(id, "Выживший")
