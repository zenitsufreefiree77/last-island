extends Node

const SAVE_PATH = "user://last_island_save.cfg"

func save_game() -> bool:
    var config = ConfigFile.new()

    config.set_value("player", "inventory", Inventory.items)

    var player = get_tree().get_first_node_in_group("player")
    if player:
        config.set_value("player", "position", player.global_position)

    config.set_value("world", "saved", true)

    var clock = get_node_or_null("/root/DayNight")
    if clock:
        config.set_value("world", "time", clock.world_time)

    var error = config.save(SAVE_PATH)
    if error != OK:
        push_error("Не удалось сохранить мир")
        return false

    print("LAST ISLAND: мир сохранён")
    return true

func load_game() -> bool:
    var config = ConfigFile.new()
    var error = config.load(SAVE_PATH)

    if error != OK:
        print("Сохранение не найдено")
        return false

    var saved_inventory = config.get_value("player", "inventory", {})

    for item in Inventory.items:
        Inventory.items[item] = int(saved_inventory.get(item, 0))

    Inventory.inventory_changed.emit()

    var player = get_tree().get_first_node_in_group("player")
    if player and config.has_section_key("player", "position"):
        player.global_position = config.get_value("player", "position")

    var clock = get_node_or_null("/root/DayNight")
    if clock and config.has_section_key("world", "time"):
        clock.world_time = config.get_value("world", "time")

    print("LAST ISLAND: мир загружен")
    return true

func has_save() -> bool:
    return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(
            ProjectSettings.globalize_path(SAVE_PATH)
        )
