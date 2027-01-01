extends CharacterBody3D

@export var walk_speed := 3.0
@export var look_sensitivity := 0.003
@export var interaction_distance := 2.8

var camera: Camera3D
var flashlight: SpotLight3D
var move_touch := Vector2.ZERO
var move_touch_id := -1
var look_touch_id := -1
var move_origin := Vector2.ZERO
var last_look := Vector2.ZERO
var gravity := 9.8

func _ready() -> void:
    name = "Player"
    gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
    var shape := CapsuleShape3D.new()
    shape.radius = 0.3
    shape.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

    camera = Camera3D.new()
    camera.name = "Camera"
    camera.position.y = 1.62
    camera.current = true
    add_child(camera)

    flashlight = SpotLight3D.new()
    flashlight.name = "Flashlight"
    flashlight.position = Vector3(0.12, -0.08, -0.2)
    flashlight.light_color = Color(0.82, 0.9, 1.0)
    flashlight.light_energy = 3.0
    flashlight.range = 18.0
    flashlight.spot_angle = 32.0
    flashlight.shadow_enabled = true
    camera.add_child(flashlight)

    var ray := RayCast3D.new()
    ray.name = "InteractionRay"
    ray.target_position = Vector3(0, 0, -interaction_distance)
    ray.collide_with_areas = true
    ray.collide_with_bodies = true
    camera.add_child(ray)

func _physics_process(delta: float) -> void:
    var input_vector := Vector2.ZERO
    if Input.is_key_pressed(KEY_A):
        input_vector.x -= 1.0
    if Input.is_key_pressed(KEY_D):
        input_vector.x += 1.0
    if Input.is_key_pressed(KEY_W):
        input_vector.y -= 1.0
    if Input.is_key_pressed(KEY_S):
        input_vector.y += 1.0
    input_vector = (input_vector + move_touch).limit_length(1.0)

    var direction := (global_transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    velocity.x = direction.x * walk_speed
    velocity.z = direction.z * walk_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_F:
            toggle_flashlight()
        elif event.keycode == KEY_E:
            interact()
        elif event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)

    var size := get_viewport().get_visible_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < size.x * 0.42 and move_touch_id == -1:
                move_touch_id = event.index
                move_origin = event.position
            elif look_touch_id == -1 and not _near_action_button(event.position, size):
                look_touch_id = event.index
                last_look = event.position
        else:
            if event.index == move_touch_id:
                move_touch_id = -1
                move_touch = Vector2.ZERO
            if event.index == look_touch_id:
                look_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch_id:
            var drag_delta: Vector2 = (event.position - move_origin) / 75.0
            move_touch = Vector2(clamp(drag_delta.x, -1.0, 1.0), clamp(drag_delta.y, -1.0, 1.0))
        elif event.index == look_touch_id:
            _look(event.position - last_look)
            last_look = event.position

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * look_sensitivity)
    camera.rotation.x = clamp(camera.rotation.x - delta.y * look_sensitivity, deg_to_rad(-78), deg_to_rad(78))

func _near_action_button(pos: Vector2, size: Vector2) -> bool:
    return pos.x > size.x * 0.76 and pos.y > size.y * 0.78

func toggle_flashlight() -> void:
    flashlight.visible = not flashlight.visible

func interact() -> void:
    var ray := camera.get_node_or_null("InteractionRay") as RayCast3D
    if ray == null:
        return
    ray.force_raycast_update()
    if ray.is_colliding():
        var target := ray.get_collider()
        if target != null and target.has_method("interact"):
            target.call("interact", self)
