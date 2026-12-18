extends Node

signal world_saved
signal world_loaded

const SAVE_PATH = "user://last_island_world.json"

var saving_enabled := true

func save_world() -> bool:
    if not saving_enabled or not multiplayer.is_server():
        return false

    var data = {
        "version": 1,
        "saved_at": Time.get_unix_time_from_system(),
        "objects": []
    }

    for node in get_tree().get_nodes_in_group("saveable"):
        if node.has_method("get_save_data"):
            data.objects.append(node.get_save_data())

    var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("Cannot open world save file")
        return false

    file.store_string(JSON.stringify(data, "\t"))
    file.close()

    world_saved.emit()
    print("LAST ISLAND: world saved")
    return true


func load_world() -> bool:
    if not multiplayer.is_server():
        return false

    if not FileAccess.file_exists(SAVE_PATH):
        print("No world save found")
        return false

    var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return false

    var parsed = JSON.parse_string(file.get_as_text())
    file.close()

    if typeof(parsed) != TYPE_DICTIONARY:
        push_error("Invalid world save")
        return false

    var saved_objects = parsed.get("objects", [])

    var objects_by_id = {}

    for node in get_tree().get_nodes_in_group("saveable"):
        if node.has_method("get_save_id"):
            objects_by_id[node.get_save_id()] = node

    for object_data in saved_objects:
        if typeof(object_data) != TYPE_DICTIONARY:
            continue

        var object_id = str(object_data.get("id", ""))

        if objects_by_id.has(object_id):
            var target = objects_by_id[object_id]
            if target.has_method("load_save_data"):
                target.load_save_data(object_data)

    world_loaded.emit()
    print("LAST ISLAND: world loaded")
    return true


func delete_world_save() -> bool:
    if not multiplayer.is_server():
        return false

    if FileAccess.file_exists(SAVE_PATH):
        return DirAccess.remove_absolute(
            ProjectSettings.globalize_path(SAVE_PATH)
        ) == OK

    return true
