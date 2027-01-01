extends CharacterBody3D

const MOUSE_SENSITIVITY := 0.0022
const TOUCH_SENSITIVITY := 0.0045
const GRAVITY := 18.0

@export var move_speed: float = 4.2
var camera: Camera3D
var controls_enabled := false
## දුරකථන joystick එකෙන් එන අගය (x = දකුණ, y = පසුපස).
var stick := Vector2.ZERO

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)
	floor_snap_length = 0.3

	camera = Camera3D.new()
	camera.position = Vector3(0, 1.58, 0)
	camera.fov = 72.0
	add_child(camera)

func set_controls(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		stick = Vector2.ZERO
		velocity = Vector3.ZERO
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventScreenDrag:
		_apply_look(event.relative * TOUCH_SENSITIVITY)
		return
	# Touch එකකින් හැදෙන ව්‍යාජ mouse events නොසලකන්න; නැත්නම් camera එක දෙගුණයක් කරකැවෙනවා.
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative * MOUSE_SENSITIVITY)
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta

	var input_dir := Vector2.ZERO
	if controls_enabled:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		input_dir = (input_dir + stick).limit_length(1.0)
	var direction := global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	velocity.x = move_toward(velocity.x, direction.x * move_speed, move_speed * 8.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * move_speed, move_speed * 8.0 * delta)
	move_and_slide()

func _apply_look(amount: Vector2) -> void:
	rotate_y(-amount.x)
	camera.rotation.x = clampf(camera.rotation.x - amount.y, deg_to_rad(-78), deg_to_rad(78))
