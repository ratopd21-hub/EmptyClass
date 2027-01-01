extends Area3D

@export_enum("key", "document") var pickup_type := "key"
@export var item_id := "classroom_101"
@export_multiline var readable_text := "На обороте записки карандашом написано: «Не ходи туда один»."

func interact(_player: Node) -> void:
    var inventory := get_tree().get_first_node_in_group("inventory")
    if inventory == null:
        return
    if pickup_type == "key":
        inventory.add_key(item_id)
        _message("Получен ключ: " + item_id)
    else:
        inventory.add_document(item_id)
        _message(readable_text)
    queue_free()

func _message(value: String) -> void:
    var hud := get_tree().get_first_node_in_group("game_hud")
    if hud != null and hud.has_method("show_message"):
        hud.show_message(value)
