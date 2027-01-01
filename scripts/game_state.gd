extends Node

signal chapter_changed(chapter: int)
signal story_flag_changed(flag_id: String, value: bool)

var elapsed_seconds := 0.0
var current_chapter := 1
var story_flags: Dictionary = {}
var ending_unlocked := false

func _process(delta: float) -> void:
    elapsed_seconds += delta

func set_flag(flag_id: String, value := true) -> void:
    story_flags[flag_id] = value
    story_flag_changed.emit(flag_id, value)

func has_flag(flag_id: String) -> bool:
    return bool(story_flags.get(flag_id, false))

func set_chapter(value: int) -> void:
    if value == current_chapter:
        return
    current_chapter = clampi(value, 1, 8)
    chapter_changed.emit(current_chapter)

func get_save_data() -> Dictionary:
    return {
        "elapsed_seconds": elapsed_seconds,
        "current_chapter": current_chapter,
        "story_flags": story_flags.duplicate(true),
        "ending_unlocked": ending_unlocked
    }

func apply_save_data(data: Dictionary) -> void:
    elapsed_seconds = float(data.get("elapsed_seconds", 0.0))
    current_chapter = int(data.get("current_chapter", 1))
    story_flags = data.get("story_flags", {}).duplicate(true)
    ending_unlocked = bool(data.get("ending_unlocked", false))
