extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_forest()
	_build_ruins()
	_spawn_player()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.18, 0.17)
	sky_mat.sky_horizon_color = Color(0.38, 0.39, 0.32)
	sky_mat.ground_bottom_color = Color(0.08, 0.09, 0.07)
	sky_mat.ground_horizon_color = Color(0.28, 0.29, 0.23)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.52, 0.43)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color(0.42, 0.46, 0.39)
	env.fog_density = 0.006
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_color = Color(0.82, 0.78, 0.63)
	sun.light_energy = 0.65
	sun.shadow_enabled = true
	add_child(sun)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh := MeshInstance3D.new()
	var shape_mesh := BoxMesh.new()
	shape_mesh.size = size
	mesh.mesh = shape_mesh
	mesh.material_override = _material(color)
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _build_ground() -> void:
	_box(self, Vector3(220, 1, 220), Vector3(0, -0.6, 0), Color(0.19, 0.22, 0.16))

func _build_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 73192
	for i in range(85):
		var x := rng.randf_range(-95, 95)
		var z := rng.randf_range(-95, 95)
		if Vector2(x, z).length() < 13.0:
			continue
		var height := rng.randf_range(4.5, 8.0)
		_box(self, Vector3(0.55, height, 0.55), Vector3(x, height * 0.5, z), Color(0.20, 0.16, 0.11))
		var crown := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.15
		cone.bottom_radius = rng.randf_range(1.4, 2.2)
		cone.height = rng.randf_range(3.0, 4.5)
		crown.mesh = cone
		crown.position = Vector3(x, height + 1.8, z)
		crown.material_override = _material(Color(0.12, 0.19, 0.13))
		add_child(crown)

func _build_ruins() -> void:
	# Small original abandoned roadside compound, assembled from simple low-poly blocks.
	_box(self, Vector3(13, 5, 0.5), Vector3(0, 2.0, -28), Color(0.30, 0.31, 0.27))
	_box(self, Vector3(0.5, 5, 10), Vector3(-6.5, 2.0, -23), Color(0.30, 0.31, 0.27))
	_box(self, Vector3(0.5, 5, 10), Vector3(6.5, 2.0, -23), Color(0.30, 0.31, 0.27))
	_box(self, Vector3(7, 0.5, 7), Vector3(19, 0.0, -39), Color(0.27, 0.28, 0.25))
	_box(self, Vector3(7, 4, 0.5), Vector3(19, 2, -42.5), Color(0.29, 0.30, 0.27))
	_box(self, Vector3(0.5, 4, 7), Vector3(15.5, 2, -39), Color(0.29, 0.30, 0.27))
	_box(self, Vector3(0.5, 4, 7), Vector3(22.5, 2, -39), Color(0.29, 0.30, 0.27))
	_box(self, Vector3(7, 0.5, 7), Vector3(19, 4, -39), Color(0.24, 0.25, 0.22))

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.2, 4)
	player.set_script(PLAYER_SCRIPT)
	add_child(player)
