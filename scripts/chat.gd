extends Control

var messages: Array = []
var message_list: VBoxContainer
var input: LineEdit
var player_name := "Выживший"

func _ready():
    build_chat()

func build_chat():
    var panel = PanelContainer.new()
    panel.position = Vector2(20, 20)
    panel.size = Vector2(420, 430)
    add_child(panel)

    var layout = VBoxContainer.new()
    panel.add_child(layout)

    var title = Label.new()
    title.text = "LAST ISLAND | ЧАТ"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(title)

    var scroll = ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(0, 320)
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(scroll)

    message_list = VBoxContainer.new()
    message_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(message_list)

    var row = HBoxContainer.new()
    layout.add_child(row)

    input = LineEdit.new()
    input.placeholder_text = "Написать сообщение..."
    input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(input)

    var send = Button.new()
    send.text = "➤"
    row.add_child(send)

    send.pressed.connect(send_message)
    input.text_submitted.connect(func(_text): send_message())

func send_message():
    var message = input.text.strip_edges()

    if message.is_empty():
        return

    message = message.substr(0, 200)

    if multiplayer.multiplayer_peer == null:
        add_message("Система", "Нет подключения к комнате")
        return

    if multiplayer.is_server():
        deliver_message.rpc(player_name, message)
    else:
        submit_message.rpc_id(1, player_name, message)

    input.clear()

@rpc("any_peer", "call_remote", "reliable")
func submit_message(sender: String, message: String):
    if not multiplayer.is_server():
        return

    var clean_message = message.strip_edges()

    if clean_message.is_empty():
        return

    deliver_message.rpc(sender.substr(0, 24), clean_message.substr(0, 200))

@rpc("authority", "call_local", "reliable")
func deliver_message(sender: String, message: String):
    add_message(sender, message)

func add_message(sender: String, message: String):
    if not is_instance_valid(message_list):
        return

    var label = Label.new()
    label.text = sender + ": " + message
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_list.add_child(label)

    messages.append({"sender": sender, "message": message})

    while messages.size() > 100:
        messages.pop_front()
        var first = message_list.get_child(0)
        message_list.remove_child(first)
        first.queue_free()
