extends Node

const SAVE_PATH = "user://last_island_save.cfg"
const AUTOSAVE_INTERVAL = 60.0

var autosave_timer := 0.0

func _process(delta):
    autosave_timer += delta

    if autosave_timer >= AUTOSAVE_INTERVAL:
        autosave_timer = 0.0

        if get_tree().get_first_node_in_group("player"):
            save_game()

func save_game() -> bool:
    var config = ConfigFile.new()

    config.set_value("player", "inventory", Inventory.items)

    var player = get_tree().get_first_node_in_group("player")

    if player:
        config.set_value("player", "position", player.global_position)
        config.set_value("player", "rotation", player.global_rotation)

    config.set_value("world", "time", DayNight.world_time)

    var chest_data = {}

    for chest in get_tree().get_nodes_in_group("chests"):
        if is_instance_valid(chest):
            chest_data[chest.chest_id] = {
                "position": chest.global_position,
                "items": chest.get_contents()
            }

    config.set_value("world", "chests", chest_data)

    var error = config.save(SAVE_PATH)

    if error != OK:
        push_error("Ошибка сохранения LAST ISLAND")
        return false

    print("LAST ISLAND: сохранение успешно")
    return true

func load_game() -> bool:
    var config = ConfigFile.new()

    if config.load(SAVE_PATH) != OK:
        print("Нового сохранения нет")
        return false

    var saved_inventory = config.get_value(
        "player", "inventory", {}
    )

    for item in Inventory.items:
        Inventory.items[item] = int(
            saved_inventory.get(item, 0)
        )

    Inventory.inventory_changed.emit()

    var player = get_tree().get_first_node_in_group("player")

    if player:
        if config.has_section_key("player", "position"):
            player.global_position = config.get_value(
                "player", "position"
            )

        if config.has_section_key("player", "rotation"):
            player.global_rotation = config.get_value(
                "player", "rotation"
            )

    DayNight.world_time = config.get_value(
        "world", "time", 8.0
    )

    var chest_data = config.get_value(
        "world", "chests", {}
    )

    for chest in get_tree().get_nodes_in_group("chests"):
        if chest_data.has(chest.chest_id):
            chest.items = chest_data[chest.chest_id]["items"]
            chest.chest_changed.emit()

    print("LAST ISLAND: сохранение загружено")
    return true

func has_save() -> bool:
    return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(
            ProjectSettings.globalize_path(SAVE_PATH)
        )
