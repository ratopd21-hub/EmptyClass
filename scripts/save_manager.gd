extends Node

const SAVE_PATH := "user://empty_class_save.cfg"

func save_game() -> bool:
    var config := ConfigFile.new()
    config.set_value("game", "state", GameState.get_save_data())
    var error := config.save(SAVE_PATH)
    if error != OK:
        push_error("EMPTY CLASS: save failed with error " + str(error))
        return false
    return true

func load_game() -> bool:
    var config := ConfigFile.new()
    var error := config.load(SAVE_PATH)
    if error != OK:
        return false
    var data: Variant = config.get_value("game", "state", {})
    if data is Dictionary:
        GameState.apply_save_data(data)
        return true
    return false

func has_save() -> bool:
    return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
