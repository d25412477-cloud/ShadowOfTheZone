extends CharacterBody3D

const SPEED := 5.0
const LOOK_SENSITIVITY := 0.003
const GRAVITY := 18.0
var camera: Camera3D
var pitch := 0.0
var move_touch := Vector2.ZERO
var look_touch := Vector2.ZERO
var active_move_touch := -1
var active_look_touch := -1

func _ready() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.62, 0)
	camera.current = true
	add_child(camera)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and active_move_touch == -1:
				active_move_touch = event.index
				move_touch = event.position
			elif active_look_touch == -1:
				active_look_touch = event.index
				look_touch = event.position
		else:
			if event.index == active_move_touch:
				active_move_touch = -1
			if event.index == active_look_touch:
				active_look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == active_move_touch:
			move_touch = event.position
		elif event.index == active_look_touch:
			_rotate_view(event.relative * 1.8)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_view(delta: Vector2) -> void:
	rotate_y(-delta.x * LOOK_SENSITIVITY)
	pitch = clampf(pitch - delta.y * LOOK_SENSITIVITY, -1.45, 1.45)
	camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.y = Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	if active_move_touch != -1:
		var offset := move_touch - _touch_origin
		input_dir = Vector2(clampf(offset.x / 65.0, -1.0, 1.0), clampf(offset.y / 65.0, -1.0, 1.0))
	input_dir = input_dir.limit_length(1.0)
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = 5.0
	move_and_slide()

var _touch_origin := Vector2.ZERO

func _process(_delta: float) -> void:
	if active_move_touch != -1 and _touch_origin == Vector2.ZERO:
		_touch_origin = move_touch
	if active_move_touch == -1:
		_touch_origin = Vector2.ZERO

func _ready_input_actions() -> void:
	pass
