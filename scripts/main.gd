extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const DOOR_SCRIPT = preload("res://scripts/door.gd")
const INVENTORY_SCRIPT = preload("res://scripts/inventory.gd")
const PICKUP_SCRIPT = preload("res://scripts/pickup.gd")

var player: CharacterBody3D
var message_label: Label

func _ready() -> void:
    add_to_group("game_hud")
    _build_environment()
    _build_school_corridor()
    _build_inventory()
    _build_player()
    _build_hud()

func _mat(color: Color, roughness := 0.92) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _add_box(parent: Node3D, label: String, size: Vector3, pos: Vector3, material: Material, collision := true) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)
    if collision:
        var body := StaticBody3D.new()
        body.name = label + "Body"
        body.position = pos
        var shape := BoxShape3D.new()
        shape.size = size
        var collider := CollisionShape3D.new()
        collider.shape = shape
        body.add_child(collider)
        parent.add_child(body)
    return mesh_instance

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.008, 0.012, 0.018)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.18, 0.2, 0.25)
    env.ambient_light_energy = 0.2
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color(0.11, 0.13, 0.17)
    env.fog_density = 0.012
    world.environment = env
    add_child(world)

    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-35, -25, 0)
    moon.light_color = Color(0.48, 0.56, 0.72)
    moon.light_energy = 0.18
    moon.shadow_enabled = true
    add_child(moon)

func _build_school_corridor() -> void:
    var floor_mat := _mat(Color(0.18, 0.17, 0.15))
    var wall_mat := _mat(Color(0.32, 0.30, 0.26))
    var ceiling_mat := _mat(Color(0.10, 0.11, 0.12))
    var wood_mat := _mat(Color(0.13, 0.085, 0.055))
    var trim_mat := _mat(Color(0.075, 0.07, 0.065))

    _add_box(self, "Floor", Vector3(8, 0.2, 28), Vector3(0, -0.1, 0), floor_mat)
    _add_box(self, "LeftWall", Vector3(0.25, 4, 28), Vector3(-4, 2, 0), wall_mat)
    _add_box(self, "RightWall", Vector3(0.25, 4, 28), Vector3(4, 2, 0), wall_mat)
    _add_box(self, "Ceiling", Vector3(8, 0.2, 28), Vector3(0, 4, 0), ceiling_mat)
    _add_box(self, "EndWall", Vector3(8, 4, 0.25), Vector3(0, 2, -14), wall_mat)

    # Door openings are wider than the door leaf, so the doorway remains traversable when open.
    for i in range(4):
        var z := 9.0 - float(i) * 6.0
        _add_box(self, "LeftWallFront" + str(i), Vector3(0.25, 4, 3.0), Vector3(-4, 2, z - 2.6), wall_mat)
        _add_box(self, "LeftWallBack" + str(i), Vector3(0.25, 4, 3.0), Vector3(-4, 2, z + 2.6), wall_mat)
        _add_door("ClassroomDoor" + str(i + 1), Vector3(-3.78, 1.25, z), wood_mat, "classroom_" + str(i + 1), i == 1)

    for i in range(4):
        var lamp := OmniLight3D.new()
        lamp.name = "CeilingLamp" + str(i + 1)
        lamp.position = Vector3(0, 3.65, 10.0 - float(i) * 7.0)
        lamp.light_color = Color(0.72, 0.68, 0.54)
        lamp.light_energy = 0.3
        lamp.omni_range = 5.0
        add_child(lamp)

    _add_box(self, "OldDeskTop", Vector3(1.25, 0.12, 0.65), Vector3(-2.2, 0.78, 2.0), wood_mat)
    _add_box(self, "DeskLeg1", Vector3(0.08, 0.72, 0.08), Vector3(-2.7, 0.36, 1.75), trim_mat)
    _add_box(self, "DeskLeg2", Vector3(0.08, 0.72, 0.08), Vector3(-1.7, 0.36, 1.75), trim_mat)
    _add_box(self, "BrokenCabinet", Vector3(0.75, 0.65, 0.45), Vector3(2.6, 0.33, -6.5), trim_mat)
    _add_key_pickup(Vector3(-2.2, 1.05, 2.0), "classroom_2")

func _add_door(label: String, pos: Vector3, material: Material, key_id: String, locked: bool) -> void:
    var door := StaticBody3D.new()
    door.name = label
    door.set_script(DOOR_SCRIPT)
    door.position = pos
    door.set("required_key", key_id)
    door.set("initially_locked", locked)
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.12, 2.5, 1.65)
    mesh_instance.mesh = mesh
    mesh_instance.material_override = material
    door.add_child(mesh_instance)
    var shape := BoxShape3D.new()
    shape.size = Vector3(0.18, 2.5, 1.65)
    var collider := CollisionShape3D.new()
    collider.shape = shape
    door.add_child(collider)
    add_child(door)

func _add_key_pickup(pos: Vector3, key_id: String) -> void:
    var pickup := Area3D.new()
    pickup.name = "KeyPickup_" + key_id
    pickup.set_script(PICKUP_SCRIPT)
    pickup.set("pickup_type", "key")
    pickup.set("item_id", key_id)
    pickup.position = pos
    var key_mesh := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.055
    mesh.bottom_radius = 0.055
    mesh.height = 0.28
    key_mesh.mesh = mesh
    var gold := _mat(Color(0.62, 0.43, 0.12), 0.35)
    key_mesh.material_override = gold
    key_mesh.rotation_degrees.z = 90
    pickup.add_child(key_mesh)
    var shape := SphereShape3D.new()
    shape.radius = 0.55
    var collider := CollisionShape3D.new()
    collider.shape = shape
    pickup.add_child(collider)
    add_child(pickup)

func _build_inventory() -> void:
    var inventory := Node.new()
    inventory.name = "Inventory"
    inventory.set_script(INVENTORY_SCRIPT)
    inventory.add_to_group("inventory")
    add_child(inventory)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 0, 11)
    add_child(player)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "HUD"
    add_child(layer)

    var title := Label.new()
    title.text = "EMPTY CLASS  •  ШКОЛА №17"
    title.position = Vector2(22, 18)
    title.add_theme_font_size_override("font_size", 18)
    title.add_theme_color_override("font_color", Color(0.78, 0.82, 0.88))
    layer.add_child(title)

    message_label = Label.new()
    message_label.position = Vector2(25, 65)
    message_label.size = Vector2(700, 70)
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_label.add_theme_font_size_override("font_size", 18)
    message_label.add_theme_color_override("font_color", Color(0.9, 0.88, 0.78))
    layer.add_child(message_label)

    var flashlight_button := Button.new()
    flashlight_button.text = "ФОНАРИК"
    flashlight_button.anchor_left = 1
    flashlight_button.anchor_top = 1
    flashlight_button.anchor_right = 1
    flashlight_button.anchor_bottom = 1
    flashlight_button.offset_left = -180
    flashlight_button.offset_top = -86
    flashlight_button.offset_right = -20
    flashlight_button.offset_bottom = -20
    flashlight_button.pressed.connect(_toggle_flashlight)
    layer.add_child(flashlight_button)

    var interact_button := Button.new()
    interact_button.text = "ОСМОТРЕТЬ"
    interact_button.anchor_left = 1
    interact_button.anchor_top = 1
    interact_button.anchor_right = 1
    interact_button.anchor_bottom = 1
    interact_button.offset_left = -180
    interact_button.offset_top = -160
    interact_button.offset_right = -20
    interact_button.offset_bottom = -94
    interact_button.pressed.connect(_interact)
    layer.add_child(interact_button)

func show_message(value: String) -> void:
    message_label.text = value
    get_tree().create_timer(3.0).timeout.connect(_clear_message)

func _clear_message() -> void:
    if is_instance_valid(message_label):
        message_label.text = ""

func _toggle_flashlight() -> void:
    if is_instance_valid(player):
        player.call("toggle_flashlight")

func _interact() -> void:
    if is_instance_valid(player):
        player.call("interact")
