extends Node3D

@export var player_camera_path: NodePath
@export var entrance_door_path: NodePath
@export var replacement_wall_path: NodePath

var has_sealed_entrance := false

func _process(_delta: float) -> void:
    if has_sealed_entrance:
        return
    var camera := get_node_or_null(player_camera_path) as Camera3D
    var door := get_node_or_null(entrance_door_path) as Node3D
    var wall := get_node_or_null(replacement_wall_path) as Node3D
    if camera == null or door == null or wall == null:
        return

    var screen_point := camera.unproject_position(door.global_position)
    var visible := not camera.is_position_behind(door.global_position)
    visible = visible and get_viewport().get_visible_rect().has_point(screen_point)
    if not visible:
        door.visible = false
        door.set_process(false)
        wall.visible = true
        has_sealed_entrance = true
        GameState.set_flag("entrance_sealed")
