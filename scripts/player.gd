extends CharacterBody3D

@export var walk_speed: float = 3.2
@export var mouse_sensitivity: float = 0.0022
@export var touch_sensitivity: float = 0.003

var view_camera: Camera3D
var flashlight: SpotLight3D
var touch_move: Vector2 = Vector2.ZERO
var left_touch_index: int = -1
var right_touch_index: int = -1
var left_touch_origin: Vector2 = Vector2.ZERO
var last_look_position: Vector2 = Vector2.ZERO
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

func _ready() -> void:
    name = "Player"
    _build_body()
    _build_camera_and_flashlight()

func _build_body() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.32
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)

func _build_camera_and_flashlight() -> void:
    view_camera = Camera3D.new()
    view_camera.name = "PlayerCamera"
    view_camera.position = Vector3(0.0, 1.62, 0.0)
    view_camera.current = true
    add_child(view_camera)

    flashlight = SpotLight3D.new()
    flashlight.name = "Flashlight"
    flashlight.position = Vector3(0.12, -0.08, -0.18)
    flashlight.rotation_degrees = Vector3(-3.0, 0.0, 0.0)
    flashlight.light_color = Color(0.82, 0.9, 1.0)
    flashlight.light_energy = 3.2
    flashlight.range = 19.0
    flashlight.spot_range = 19.0
    flashlight.spot_angle = 34.0
    flashlight.shadow_enabled = true
    view_camera.add_child(flashlight)

func _physics_process(delta: float) -> void:
    var move_input := Vector2.ZERO

    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        move_input.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        move_input.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        move_input.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        move_input.y += 1.0

    move_input += touch_move
    move_input = move_input.limit_length(1.0)

    var direction := (global_transform.basis * Vector3(move_input.x, 0.0, move_input.y)).normalized()
    if direction.length_squared() > 0.001:
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * 7.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * 7.0 * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_F:
            toggle_flashlight()
        elif event.keycode == KEY_ESCAPE:
            if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            else:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if DisplayServer.get_name() != "headless":
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        view_camera.rotation.x = clamp(
            view_camera.rotation.x - event.relative.y * mouse_sensitivity,
            deg_to_rad(-78.0),
            deg_to_rad(78.0)
        )

    var screen_width := get_viewport().get_visible_rect().size.x
    var screen_height := get_viewport().get_visible_rect().size.y

    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < screen_width * 0.45 and left_touch_index == -1:
                left_touch_index = event.index
                left_touch_origin = event.position
                touch_move = Vector2.ZERO
            elif right_touch_index == -1 and not _is_flashlight_button_area(event.position, screen_width, screen_height):
                right_touch_index = event.index
                last_look_position = event.position
        else:
            if event.index == left_touch_index:
                left_touch_index = -1
                touch_move = Vector2.ZERO
            if event.index == right_touch_index:
                right_touch_index = -1

    elif event is InputEventScreenDrag:
        if event.index == left_touch_index:
            var drag := (event.position - left_touch_origin) / 78.0
            touch_move = Vector2(clamp(drag.x, -1.0, 1.0), clamp(drag.y, -1.0, 1.0))
        elif event.index == right_touch_index:
            var look_delta := event.position - last_look_position
            rotate_y(-look_delta.x * touch_sensitivity)
            view_camera.rotation.x = clamp(
                view_camera.rotation.x - look_delta.y * touch_sensitivity,
                deg_to_rad(-78.0),
                deg_to_rad(78.0)
            )
            last_look_position = event.position

func _is_flashlight_button_area(position: Vector2, screen_width: float, screen_height: float) -> bool:
    return position.x > screen_width * 0.72 and position.y > screen_height * 0.78

func toggle_flashlight() -> void:
    if is_instance_valid(flashlight):
        flashlight.visible = not flashlight.visible
