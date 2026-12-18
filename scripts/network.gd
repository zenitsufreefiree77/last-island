extends Node

signal status_changed(message)

const PORT = 2456
const MAX_CLIENTS = 1

var peer: ENetMultiplayerPeer

func host_game():
    peer = ENetMultiplayerPeer.new()

    var error = peer.create_server(PORT, MAX_CLIENTS)

    if error != OK:
        status_changed.emit("Ошибка создания комнаты: " + str(error))
        return

    multiplayer.multiplayer_peer = peer

    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)

    status_changed.emit("Комната создана. Ожидаем друга...")

func join_game(address: String):
    peer = ENetMultiplayerPeer.new()

    var error = peer.create_client(address, PORT)

    if error != OK:
        status_changed.emit("Ошибка подключения: " + str(error))
        return

    multiplayer.multiplayer_peer = peer

    multiplayer.connected_to_server.connect(_on_connected)
    multiplayer.connection_failed.connect(_on_connection_failed)
    multiplayer.server_disconnected.connect(_on_disconnected)

    status_changed.emit("Подключаемся к комнате...")

func _on_peer_connected(id):
    status_changed.emit("Друг подключился! ID: " + str(id))

func _on_peer_disconnected(id):
    status_changed.emit("Игрок отключился: " + str(id))

func _on_connected():
    status_changed.emit("Успешное подключение к комнате!")

func _on_connection_failed():
    status_changed.emit("Не удалось подключиться.")

func _on_disconnected():
    status_changed.emit("Соединение с хостом потеряно.")

func leave_game():
    multiplayer.multiplayer_peer = null
    peer = null
    status_changed.emit("Вы вышли из комнаты.")
