extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

const BUILDING_WIDTH := 40.0
const BUILDING_LENGTH := 54.0
const FLOOR_HEIGHT := 4.2
const WALL_HEIGHT := 3.65
const WALL_THICKNESS := 0.28
const CORRIDOR_HALF_WIDTH := 3.0
const ROOM_CENTERS := [-15.0, -5.0, 5.0, 15.0]

var player: CharacterBody3D
var message_label: Label

func _ready() -> void:
    _build_environment()
    _build_school()
    _build_player()
    _build_hud()

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.88
    return material

func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material: Material, collision := true) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = node_name
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)

    if collision:
        var body := StaticBody3D.new()
        body.name = node_name + "_Collision"
        body.position = pos
        var shape := BoxShape3D.new()
        shape.size = size
        var collider := CollisionShape3D.new()
        collider.shape = shape
        body.add_child(collider)
        parent.add_child(body)

func _wall_z(parent: Node3D, x: float, z_center: float, length: float, floor_y: float, material: Material, label: String) -> void:
    _box(parent, label, Vector3(WALL_THICKNESS, WALL_HEIGHT, length),
        Vector3(x, floor_y + WALL_HEIGHT * 0.5, z_center), material)

func _wall_x(parent: Node3D, x_center: float, z: float, length: float, floor_y: float, material: Material, label: String) -> void:
    _box(parent, label, Vector3(length, WALL_HEIGHT, WALL_THICKNESS),
        Vector3(x_center, floor_y + WALL_HEIGHT * 0.5, z), material)

func _wall_with_door(parent: Node3D, x: float, z_center: float, floor_y: float, material: Material, label: String) -> void:
    var opening := 1.65
    var segment := 5.0 - opening
    var side_length := segment * 0.5
    _wall_z(parent, x, z_center - opening * 0.5 - side_length * 0.5, side_length, floor_y, material, label + "_A")
    _wall_z(parent, x, z_center + opening * 0.5 + side_length * 0.5, side_length, floor_y, material, label + "_B")
    _box(parent, label + "_Header", Vector3(WALL_THICKNESS, 0.45, opening),
        Vector3(x, floor_y + WALL_HEIGHT - 0.225, z_center), material)

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.68, 0.76, 0.84)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(1.0, 0.98, 0.94)
    env.ambient_light_energy = 1.0
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = false
    world.environment = env
    add_child(world)

    var daylight := DirectionalLight3D.new()
    daylight.name = "NeutralDaylight"
    daylight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
    daylight.light_color = Color(1.0, 0.96, 0.88)
    daylight.light_energy = 1.15
    daylight.shadow_enabled = true
    add_child(daylight)

func _build_school() -> void:
    var floor_mat := _material(Color(0.72, 0.72, 0.68))
    var wall_mat := _material(Color(0.82, 0.82, 0.78))
    var inner_mat := _material(Color(0.76, 0.78, 0.77))
    var roof_mat := _material(Color(0.68, 0.70, 0.70))
    var stair_mat := _material(Color(0.70, 0.70, 0.67))

    for floor_index in range(2):
        var y := float(floor_index) * FLOOR_HEIGHT
        _build_floor_plate(floor_index, y, floor_mat)
        _build_floor_walls(floor_index, y, wall_mat, inner_mat)

    _box(self, "RoofSlab", Vector3(BUILDING_WIDTH, 0.3, BUILDING_LENGTH),
        Vector3(0, FLOOR_HEIGHT * 2.0 + 0.15, 0), roof_mat)

    _build_staircase(stair_mat)
    _build_entrance_canopy(wall_mat)

func _build_floor_plate(floor_index: int, y: float, material: Material) -> void:
    var slab_y := y - 0.12
    var slab_height := 0.24
    if floor_index == 0:
        _box(self, "GroundFloorSlab", Vector3(BUILDING_WIDTH, slab_height, BUILDING_LENGTH),
            Vector3(0, slab_y, 0), material)
        return

    # Upper floor is split to leave a real stairwell opening.
    _box(self, "UpperFloor_West", Vector3(28.0, slab_height, BUILDING_LENGTH),
        Vector3(-6.0, slab_y, 0), material)
    _box(self, "UpperFloor_East", Vector3(4.0, slab_height, BUILDING_LENGTH),
        Vector3(18.0, slab_y, 0), material)
    _box(self, "UpperFloor_StairFront", Vector3(8.0, slab_height, 3.0),
        Vector3(12.0, slab_y, -23.5), material)
    _box(self, "UpperFloor_StairBack", Vector3(8.0, slab_height, 16.0),
        Vector3(12.0, slab_y, 0.0), material)
    _box(self, "UpperFloor_StairLanding", Vector3(8.0, slab_height, 2.6),
        Vector3(12.0, slab_y, -9.3), material)

func _build_floor_walls(floor_index: int, y: float, outer_mat: Material, inner_mat: Material) -> void:
    var tag := "Ground" if floor_index == 0 else "Upper"
    var left_x := -BUILDING_WIDTH * 0.5
    var right_x := BUILDING_WIDTH * 0.5
    var front_z := BUILDING_LENGTH * 0.5
    var back_z := -BUILDING_LENGTH * 0.5

    # Long outer walls have broad empty window apertures.
    for center in ROOM_CENTERS:
        _wall_z(self, left_x, center - 2.5, 3.5, y, outer_mat, tag + "_OuterLeft_A_" + str(center))
        _wall_z(self, left_x, center + 2.5, 3.5, y, outer_mat, tag + "_OuterLeft_B_" + str(center))
        _wall_z(self, right_x, center - 2.5, 3.5, y, outer_mat, tag + "_OuterRight_A_" + str(center))
        _wall_z(self, right_x, center + 2.5, 3.5, y, outer_mat, tag + "_OuterRight_B_" + str(center))

    # Close the wall sections between windows and at both building ends.
    for gap_center in [-10.0, 0.0, 10.0]:
        _wall_z(self, left_x, gap_center, 1.5, y, outer_mat, tag + "_OuterLeft_Between_" + str(gap_center))
        _wall_z(self, right_x, gap_center, 1.5, y, outer_mat, tag + "_OuterRight_Between_" + str(gap_center))
    _wall_z(self, left_x, -23.125, 7.75, y, outer_mat, tag + "_OuterLeft_EndBack")
    _wall_z(self, left_x, 23.125, 7.75, y, outer_mat, tag + "_OuterLeft_EndFront")
    _wall_z(self, right_x, -23.125, 7.75, y, outer_mat, tag + "_OuterRight_EndBack")
    _wall_z(self, right_x, 23.125, 7.75, y, outer_mat, tag + "_OuterRight_EndFront")

    # End walls; the front has a central entrance opening on the ground floor.
    _wall_x(self, -10.0, back_z, 20.0, y, outer_mat, tag + "_BackWall_L")
    _wall_x(self, 10.0, back_z, 20.0, y, outer_mat, tag + "_BackWall_R")
    if floor_index == 0:
        _wall_x(self, -12.0, front_z, 16.0, y, outer_mat, tag + "_FrontWall_L")
        _wall_x(self, 12.0, front_z, 16.0, y, outer_mat, tag + "_FrontWall_R")
        _box(self, tag + "_EntranceHeader", Vector3(8.0, 0.55, WALL_THICKNESS),
            Vector3(0, y + WALL_HEIGHT - 0.275, front_z), outer_mat)
    else:
        _wall_x(self, 0.0, front_z, BUILDING_WIDTH, y, outer_mat, tag + "_FrontWall")

    # Hallway walls and door openings to eight rooms on each side.
    for center in ROOM_CENTERS:
        _wall_with_door(self, -CORRIDOR_HALF_WIDTH, center, y, inner_mat, tag + "_LeftDoorOpening_" + str(center))
        _wall_with_door(self, CORRIDOR_HALF_WIDTH, center, y, inner_mat, tag + "_RightDoorOpening_" + str(center))

    # Partitions between classroom bays, leaving the central hall continuous.
    for boundary in [-20.0, -10.0, 0.0, 10.0, 20.0]:
        _wall_x(self, -11.5, boundary, 17.0, y, inner_mat, tag + "_LeftPartition_" + str(boundary))
        if boundary == -20.0 or boundary == -10.0:
            # Keep the stairwell passage clear on the right wing.
            _wall_x(self, 6.6, boundary, 7.2, y, inner_mat, tag + "_RightPartition_A_" + str(boundary))
            _wall_x(self, 17.0, boundary, 6.0, y, inner_mat, tag + "_RightPartition_B_" + str(boundary))
        else:
            _wall_x(self, 11.5, boundary, 17.0, y, inner_mat, tag + "_RightPartition_" + str(boundary))

    # The central corridor remains fully open from the entrance to the rear hall.

func _build_staircase(material: Material) -> void:
    var steps := 14
    var rise := FLOOR_HEIGHT / float(steps)
    var depth := 0.82
    var start_z := -22.0
    var x := 12.0
    for i in range(steps):
        var h := rise * float(i + 1)
        var step := BoxMesh.new()
        step.size = Vector3(3.2, rise, depth)
        var mesh_instance := MeshInstance3D.new()
        mesh_instance.name = "StairStep_" + str(i + 1)
        mesh_instance.mesh = step
        mesh_instance.material_override = material
        mesh_instance.position = Vector3(x, h - rise * 0.5, start_z + depth * float(i) + depth * 0.5)
        add_child(mesh_instance)

        var body := StaticBody3D.new()
        body.position = mesh_instance.position
        var shape := BoxShape3D.new()
        shape.size = step.size
        var collider := CollisionShape3D.new()
        collider.shape = shape
        body.add_child(collider)
        add_child(body)

    # Simple solid parapets define the stairwell without decorative details.
    _box(self, "StairSideLeft", Vector3(0.18, 1.1, 11.8),
        Vector3(10.3, 2.1, -16.3), material)
    _box(self, "StairSideRight", Vector3(0.18, 1.1, 11.8),
        Vector3(13.7, 2.1, -16.3), material)

func _build_entrance_canopy(material: Material) -> void:
    _box(self, "EntranceCanopy", Vector3(10.0, 0.22, 3.0),
        Vector3(0, 3.2, 28.0), material)
    _box(self, "EntrancePillarLeft", Vector3(0.35, 3.2, 0.35),
        Vector3(-4.4, 1.6, 29.0), material)
    _box(self, "EntrancePillarRight", Vector3(0.35, 3.2, 0.35),
        Vector3(4.4, 1.6, 29.0), material)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 0.02, 22.0)
    add_child(player)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "HUD"
    layer.add_to_group("game_hud")
    add_child(layer)

    message_label = Label.new()
    message_label.position = Vector2(18, 72)
    message_label.add_theme_font_size_override("font_size", 17)
    message_label.add_theme_color_override("font_color", Color(0.08, 0.12, 0.16))
    layer.add_child(message_label)

    var title := Label.new()
    title.text = "EMPTY CLASS  |  ШКОЛА №17  |  АРХИТЕКТУРНЫЙ БЛОК-АУТ"
    title.position = Vector2(18, 14)
    title.add_theme_font_size_override("font_size", 18)
    title.add_theme_color_override("font_color", Color(0.12, 0.15, 0.18))
    layer.add_child(title)

    var hint := Label.new()
    hint.text = "Слева — движение   •   Справа — обзор   •   Кнопки — действия"
    hint.position = Vector2(18, 42)
    hint.add_theme_font_size_override("font_size", 15)
    hint.add_theme_color_override("font_color", Color(0.15, 0.18, 0.2))
    layer.add_child(hint)

    var flashlight_button := Button.new()
    flashlight_button.text = "ФОНАРИК"
    flashlight_button.anchor_left = 1.0
    flashlight_button.anchor_top = 1.0
    flashlight_button.anchor_right = 1.0
    flashlight_button.anchor_bottom = 1.0
    flashlight_button.offset_left = -170
    flashlight_button.offset_top = -82
    flashlight_button.offset_right = -18
    flashlight_button.offset_bottom = -18
    flashlight_button.pressed.connect(_toggle_flashlight)
    layer.add_child(flashlight_button)

    var interact_button := Button.new()
    interact_button.text = "ДЕЙСТВИЕ"
    interact_button.anchor_left = 1.0
    interact_button.anchor_top = 1.0
    interact_button.anchor_right = 1.0
    interact_button.anchor_bottom = 1.0
    interact_button.offset_left = -170
    interact_button.offset_top = -154
    interact_button.offset_right = -18
    interact_button.offset_bottom = -90
    interact_button.pressed.connect(_interact)
    layer.add_child(interact_button)

func show_message(value: String) -> void:
    if is_instance_valid(message_label):
        message_label.text = value

func _toggle_flashlight() -> void:
    if is_instance_valid(player):
        player.call("toggle_flashlight")

func _interact() -> void:
    if is_instance_valid(player):
        player.call("interact")
