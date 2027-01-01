extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

var player: CharacterBody3D

func _ready() -> void:
    _build_environment()
    _build_corridor()
    _build_player()
    _build_mobile_interface()

func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _box(parent: Node3D, box_name: String, size: Vector3, position: Vector3, material: Material) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.name = box_name
    var mesh := BoxMesh.new()
    mesh.size = size
    instance.mesh = mesh
    instance.position = position
    instance.material_override = material
    parent.add_child(instance)

    var body := StaticBody3D.new()
    body.name = box_name + "Collision"
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    body.position = position
    parent.add_child(body)
    return instance

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.012, 0.016, 0.022)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.19, 0.22, 0.28)
    environment.ambient_light_energy = 0.22
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.12, 0.14, 0.18)
    environment.fog_density = 0.018
    world.environment = environment
    add_child(world)

    var moonlight := DirectionalLight3D.new()
    moonlight.name = "WeakWindowLight"
    moonlight.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
    moonlight.light_color = Color(0.48, 0.58, 0.78)
    moonlight.light_energy = 0.16
    moonlight.shadow_enabled = true
    add_child(moonlight)

func _build_corridor() -> void:
    var floor_mat := _material(Color(0.16, 0.17, 0.17))
    var wall_mat := _material(Color(0.34, 0.32, 0.28))
    var ceiling_mat := _material(Color(0.12, 0.13, 0.14))
    var door_mat := _material(Color(0.19, 0.13, 0.09))
    var trim_mat := _material(Color(0.08, 0.075, 0.065))

    _box(self, "WornFloor", Vector3(10.0, 0.22, 32.0), Vector3(0.0, -0.11, 0.0), floor_mat)
    _box(self, "LeftWall", Vector3(0.3, 4.2, 32.0), Vector3(-5.0, 2.0, 0.0), wall_mat)
    _box(self, "RightWall", Vector3(0.3, 4.2, 32.0), Vector3(5.0, 2.0, 0.0), wall_mat)
    _box(self, "Ceiling", Vector3(10.0, 0.25, 32.0), Vector3(0.0, 4.15, 0.0), ceiling_mat)
    _box(self, "FarWall", Vector3(10.0, 4.2, 0.3), Vector3(0.0, 2.0, -16.0), wall_mat)
    _box(self, "EntryWall", Vector3(10.0, 4.2, 0.3), Vector3(0.0, 2.0, 16.0), wall_mat)

    for index in range(5):
        var z := 11.0 - float(index) * 5.2
        _box(self, "ClassroomDoorL" + str(index + 1), Vector3(0.09, 2.5, 1.35), Vector3(-4.78, 1.3, z), door_mat)
        _box(self, "ClassroomDoorR" + str(index + 1), Vector3(0.09, 2.5, 1.35), Vector3(4.78, 1.3, z - 2.4), door_mat)
        _box(self, "DoorFrameL" + str(index + 1), Vector3(0.12, 2.75, 1.52), Vector3(-4.83, 1.38, z), trim_mat)
        _box(self, "DoorFrameR" + str(index + 1), Vector3(0.12, 2.75, 1.52), Vector3(4.83, 1.38, z - 2.4), trim_mat)

    for index in range(4):
        var z := 11.0 - float(index) * 7.0
        var lamp := OmniLight3D.new()
        lamp.name = "FlickeringCeilingLamp" + str(index + 1)
        lamp.position = Vector3(0.0, 3.72, z)
        lamp.light_color = Color(0.78, 0.73, 0.59)
        lamp.light_energy = 0.28
        lamp.omni_range = 5.5
        add_child(lamp)

    _box(self, "AbandonedDesk", Vector3(1.4, 0.12, 0.7), Vector3(-2.8, 0.85, 2.0), door_mat)
    _box(self, "DeskLegA", Vector3(0.09, 0.8, 0.09), Vector3(-3.35, 0.4, 1.72), trim_mat)
    _box(self, "DeskLegB", Vector3(0.09, 0.8, 0.09), Vector3(-2.25, 0.4, 1.72), trim_mat)
    _box(self, "FallenCabinet", Vector3(0.8, 0.7, 0.45), Vector3(2.9, 0.35, -7.0), trim_mat)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0.0, 0.0, 12.0)
    add_child(player)

func _build_mobile_interface() -> void:
    var layer := CanvasLayer.new()
    layer.name = "MobileHUD"
    add_child(layer)

    var hint := Label.new()
    hint.text = "EMPTY CLASS  |  ШКОЛА №17\nСлева — движение   Справа — осмотр"
    hint.position = Vector2(22.0, 18.0)
    hint.add_theme_color_override("font_color", Color(0.78, 0.82, 0.88, 0.88))
    hint.add_theme_font_size_override("font_size", 17)
    hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(hint)

    var flashlight_button := Button.new()
    flashlight_button.name = "FlashlightButton"
    flashlight_button.text = "ФОНАРИК"
    flashlight_button.anchor_left = 1.0
    flashlight_button.anchor_top = 1.0
    flashlight_button.anchor_right = 1.0
    flashlight_button.anchor_bottom = 1.0
    flashlight_button.offset_left = -190.0
    flashlight_button.offset_top = -88.0
    flashlight_button.offset_right = -22.0
    flashlight_button.offset_bottom = -24.0
    flashlight_button.add_theme_font_size_override("font_size", 20)
    flashlight_button.pressed.connect(_on_flashlight_pressed)
    layer.add_child(flashlight_button)

func _on_flashlight_pressed() -> void:
    if is_instance_valid(player) and player.has_method("toggle_flashlight"):
        player.toggle_flashlight()
