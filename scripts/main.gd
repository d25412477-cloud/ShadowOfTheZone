extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const WORLD_SIZE := 240.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 73192
	_build_environment()
	_build_ground()
	_build_road()
	_build_forest()
	_build_checkpoint()
	_build_scatter()
	_spawn_player()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.10, 0.16, 0.16)
	sky_mat.sky_horizon_color = Color(0.38, 0.39, 0.32)
	sky_mat.ground_bottom_color = Color(0.07, 0.08, 0.06)
	sky_mat.ground_horizon_color = Color(0.27, 0.28, 0.22)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.52, 0.43)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color(0.42, 0.46, 0.39)
	env.fog_density = 0.0045
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_color = Color(0.82, 0.78, 0.63)
	sun.light_energy = 0.62
	sun.shadow_enabled = true
	add_child(sun)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, collision := true) -> void:
	var holder: Node3D
	if collision:
		var body := StaticBody3D.new()
		holder = body
		var hit := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		hit.shape = shape
		body.add_child(hit)
	else:
		holder = Node3D.new()
	holder.position = pos
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	mesh.material_override = _mat(color)
	holder.add_child(mesh)
	parent.add_child(holder)

func _build_ground() -> void:
	_box(self, Vector3(WORLD_SIZE, 1, WORLD_SIZE), Vector3(0, -0.6, 0), Color(0.18, 0.21, 0.15))

func _build_road() -> void:
	_box(self, Vector3(7, 0.08, 180), Vector3(0, -0.05, -26), Color(0.24, 0.23, 0.19), false)
	for z in range(-110, 70, 18):
		_box(self, Vector3(0.16, 0.025, 5), Vector3(0, 0.01, z), Color(0.53, 0.48, 0.34), false)

func _tree(x: float, z: float) -> void:
	var height := rng.randf_range(4.8, 7.5)
	_box(self, Vector3(0.42, height, 0.42), Vector3(x, height * 0.5, z), Color(0.19, 0.14, 0.10))
	var crown := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.08
	cone.bottom_radius = rng.randf_range(1.25, 1.9)
	cone.height = rng.randf_range(3.0, 4.3)
	crown.mesh = cone
	crown.position = Vector3(x, height + 1.5, z)
	crown.material_override = _mat(Color(0.10, 0.17, 0.11))
	add_child(crown)

func _build_forest() -> void:
	for i in range(155):
		var x := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
		var z := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
		if absf(x) < 8.0 or (Vector2(x - 18, z + 39).length() < 17.0):
			continue
		_tree(x, z)

func _build_checkpoint() -> void:
	var concrete := Color(0.30, 0.31, 0.27)
	var roof := Color(0.20, 0.22, 0.19)
	# Roadside guard post with an open doorway.
	_box(self, Vector3(10, 4.4, 0.45), Vector3(0, 2.2, -29), concrete)
	_box(self, Vector3(0.45, 4.4, 7), Vector3(-5, 2.2, -25.5), concrete)
	_box(self, Vector3(0.45, 4.4, 7), Vector3(5, 2.2, -25.5), concrete)
	_box(self, Vector3(10.5, 0.45, 8), Vector3(0, 4.45, -25.5), roof)
	_box(self, Vector3(0.4, 1.4, 0.4), Vector3(-3.5, 0.7, -21.8), Color(0.12, 0.13, 0.12))
	_box(self, Vector3(0.4, 1.4, 0.4), Vector3(3.5, 0.7, -21.8), Color(0.12, 0.13, 0.12))
	# Broken perimeter wall and a small utility shed.
	_box(self, Vector3(20, 2.2, 0.35), Vector3(-15, 1.1, -42), concrete)
	_box(self, Vector3(0.35, 2.2, 12), Vector3(-25, 1.1, -36), concrete)
	_box(self, Vector3(8, 0.35, 7), Vector3(19, 0.0, -44), roof)
	_box(self, Vector3(8, 3.2, 0.35), Vector3(19, 1.6, -47.3), concrete)
	_box(self, Vector3(0.35, 3.2, 7), Vector3(15, 1.6, -44), concrete)
	_box(self, Vector3(0.35, 3.2, 7), Vector3(23, 1.6, -44), concrete)
	_box(self, Vector3(8, 0.35, 7), Vector3(19, 3.2, -44), roof)
	# Road barrier.
	_box(self, Vector3(5.5, 0.45, 0.45), Vector3(7.8, 1.0, -17), Color(0.48, 0.35, 0.18))

func _build_scatter() -> void:
	for i in range(28):
		var x := rng.randf_range(-75, 75)
		var z := rng.randf_range(-85, 85)
		if absf(x) < 10.0:
			continue
		var rock := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(0.35, 1.0)
		mesh.height = mesh.radius * 1.3
		rock.mesh = mesh
		rock.position = Vector3(x, mesh.radius * 0.55, z)
		rock.scale = Vector3(1.4, 0.75, 1.0)
		rock.material_override = _mat(Color(0.25, 0.27, 0.23))
		add_child(rock)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.2, 5)
	player.set_script(PLAYER_SCRIPT)
	add_child(player)
