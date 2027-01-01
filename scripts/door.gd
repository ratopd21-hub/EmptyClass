extends StaticBody3D

@export var required_key := ""
@export var initially_locked := false

var is_open := false
var is_locked := false
var closed_position := Vector3.ZERO
var open_position := Vector3.ZERO

func _ready() -> void:
    is_locked = initially_locked
    closed_position = position
    open_position = position + Vector3(0, 0, -1.15)

func interact(player: Node) -> void:
    if is_locked:
        var inventory := get_tree().get_first_node_in_group("inventory")
        if inventory != null and inventory.has_method("has_key") and inventory.has_key(required_key):
            is_locked = false
            _show_message("Замок щёлкнул. Дверь теперь открывается.")
        else:
            _show_message("Заперто. Нужен подходящий ключ.")
            return

    is_open = not is_open
    var destination := open_position if is_open else closed_position
    var tween := create_tween()
    tween.tween_property(self, "position", destination, 0.35)
    _show_message("Дверь открыта." if is_open else "Дверь закрыта.")

func _show_message(value: String) -> void:
    var hud := get_tree().get_first_node_in_group("game_hud")
    if hud != null and hud.has_method("show_message"):
        hud.show_message(value)
