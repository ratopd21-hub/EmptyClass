extends Node

func _ready() -> void:
    add_to_group("inventory")

signal inventory_changed

var keys: Dictionary = {}
var documents: Array[String] = []

func add_key(key_id: String) -> void:
    if key_id.is_empty():
        return
    keys[key_id] = true
    inventory_changed.emit()

func has_key(key_id: String) -> bool:
    return bool(keys.get(key_id, false))

func add_document(document_id: String) -> void:
    if document_id.is_empty() or documents.has(document_id):
        return
    documents.append(document_id)
    inventory_changed.emit()
