extends CharacterBody3D

const WALK_SPEED := 4.2
const SPRINT_SPEED := 6.2
const GRAVITY := 18.0
const LOOK_SENSITIVITY := 0.0028
const JOYSTICK_RADIUS := 82.0

var camera: Camera3D
var pitch := 0.0
var move_finger := -1
var look_finger := -1
var move_origin := Vector2.ZERO
var move_position := Vector2.ZERO
var sprinting := false
var hud_layer: CanvasLayer
var status_label: Label
var joystick_base: ColorRect
var joystick_knob: ColorRect

func _ready() -> void:
	camera = Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.position = Vector3(0, 0.62, 0)
	camera.current = true
	camera.fov = 78.0
	add_child(camera)
	_build_hud()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 5
	add_child(hud_layer)

	status_label = Label.new()
	status_label.position = Vector2(18, 16)
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.add_theme_color_override("font_color", Color(0.82, 0.88, 0.78))
	status_label.text = "ZONE: SHADOW   |   09:42\nЗдоровье 100%   |   Выносливость 100%"
	hud_layer.add_child(status_label)

	var objective := Label.new()
	objective.text = "ЗАДАНИЕ: Осмотрите заброшенный блокпост"
	objective.position = Vector2(18, 66)
	objective.add_theme_font_size_override("font_size", 14)
	objective.add_theme_color_override("font_color", Color(0.85, 0.78, 0.55))
	hud_layer.add_child(objective)

	var reticle := Label.new()
	reticle.text = "+"
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.position = Vector2(-7, -14)
	reticle.add_theme_font_size_override("font_size", 25)
	reticle.add_theme_color_override("font_color", Color(0.85, 0.9, 0.82, 0.8))
	hud_layer.add_child(reticle)

	joystick_base = ColorRect.new()
	joystick_base.color = Color(0.7, 0.78, 0.72, 0.16)
	joystick_base.size = Vector2(116, 116)
	joystick_base.set_anchors_preset(Control.PRESET_TOP_LEFT)
	joystick_base.position = Vector2(35, get_viewport().get_visible_rect().size.y - 151)
	joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(joystick_base)

	joystick_knob = ColorRect.new()
	joystick_knob.color = Color(0.82, 0.9, 0.82, 0.35)
	joystick_knob.size = Vector2(48, 48)
	joystick_knob.position = Vector2(34, 34)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_base.add_child(joystick_knob)

	var hint := Label.new()
	hint.text = "ЛЕВАЯ СТОРОНА — ДВИЖЕНИЕ     ПРАВАЯ — ОБЗОР"
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.position = Vector2(0, -27)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.8, 0.84, 0.77, 0.65))
	hud_layer.add_child(hint)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var width := get_viewport().get_visible_rect().size.x
			if event.position.x < width * 0.48 and move_finger == -1:
				move_finger = event.index
				move_origin = event.position
				move_position = event.position
				joystick_base.position = move_origin - Vector2(58, 58)
				joystick_base.visible = true
				joystick_knob.position = Vector2(34, 34)
			elif look_finger == -1:
				look_finger = event.index
		else:
			if event.index == move_finger:
				move_finger = -1
				joystick_base.visible = false
			if event.index == look_finger:
				look_finger = -1
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			move_position = event.position
			var offset := (move_position - move_origin).limit_length(JOYSTICK_RADIUS)
			joystick_knob.position = Vector2(34, 34) + offset * 0.42
		elif event.index == look_finger:
			_rotate_view(event.relative * 1.8)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if event.keycode == KEY_SHIFT:
			sprinting = true
	elif event is InputEventKey and not event.pressed and event.keycode == KEY_SHIFT:
		sprinting = false
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_view(delta: Vector2) -> void:
	rotate_y(-delta.x * LOOK_SENSITIVITY)
	pitch = clampf(pitch - delta.y * LOOK_SENSITIVITY, -1.42, 1.42)
	camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	)
	if move_finger != -1:
		var offset := (move_position - move_origin).limit_length(JOYSTICK_RADIUS)
		input_dir = Vector2(offset.x, offset.y) / JOYSTICK_RADIUS
	input_dir = input_dir.limit_length(1.0)

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := SPRINT_SPEED if sprinting or Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = 5.0
	move_and_slide()
