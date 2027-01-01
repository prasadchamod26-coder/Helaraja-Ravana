extends Node3D
## උපත් මණ්ඩපය: පරිසරය, ආලෝකය, ගැටුම් හැඩ සහ චරිත.

const PLATFORM_TOP := 0.28
const PLATFORM_TOP_RADIUS := 8.2
const PLATFORM_BOTTOM_RADIUS := 9.2
const GROUND_TOP := -0.15
const CRADLE := Vector3(0, 0, -0.65)

var cinematic_camera: Camera3D
var birth_light: OmniLight3D
var _fires: Array[OmniLight3D] = []
var _people: Array[Node3D] = []
var _time := 0.0

func _ready() -> void:
	_build_environment()
	_build_platform()
	_build_pillars()
	_build_cradle()
	_build_lamps()
	_build_landscape()
	_build_gate()
	_build_boundaries()
	_build_people()

	cinematic_camera = Camera3D.new()
	cinematic_camera.position = Vector3(0, 3.4, 14.5)
	cinematic_camera.fov = 62.0
	add_child(cinematic_camera)
	cinematic_camera.look_at(Vector3(0, 2.0, CRADLE.z), Vector3.UP)

func _process(delta: float) -> void:
	_time += delta
	for i in _fires.size():
		_fires[i].light_energy = 1.35 + sin(_time * 9.0 + i * 1.7) * 0.14 + sin(_time * 23.0 + i) * 0.07
	for i in _people.size():
		_people[i].scale.y = 1.0 + sin(_time * 1.6 + i * 2.0) * 0.006

## උපත් සිනමා කැමරා චලනය. අවසන් වූ විට ආපසු එයි.
func play_birth_cinematic(portrait: bool) -> void:
	var tween := create_tween().set_parallel(true)
	var end := _cinematic_end(portrait)
	for property in end:
		tween.tween_property(cinematic_camera, property, end[property], 3.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(birth_light, "light_energy", 5.0, 2.4)
	await tween.finished

## තිරය හරවූ විට අවසන් කැමරා රාමුව නැවත සකසයි.
func frame_cinematic(portrait: bool) -> void:
	var end := _cinematic_end(portrait)
	for property in end:
		cinematic_camera.set(property, end[property])

func _cinematic_end(portrait: bool) -> Dictionary:
	if portrait:
		return {"position": Vector3(0, 3.6, 10.5), "rotation": Vector3(deg_to_rad(-13.0), 0, 0), "fov": 58.0}
	return {"position": Vector3(0, 3.4, 6.0), "rotation": Vector3(deg_to_rad(-17.0), 0, 0), "fov": 47.0}

# --- ගොඩනැගීමේ උපකාරක ---

func _material(color: Color, roughness := 0.72, metallic := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = pos
	item.material_override = mat
	parent.add_child(item)
	return item

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _mesh(parent, mesh, pos, mat)

func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material, top_radius := -1.0, segments := 20) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	return _mesh(parent, mesh, pos, mat)

func _sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material, stretch := Vector3.ONE) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 20
	mesh.rings = 12
	var item := _mesh(parent, mesh, pos, mat)
	item.scale = stretch
	return item

func _ring(parent: Node3D, inner: float, outer: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 64
	mesh.ring_segments = 12
	return _mesh(parent, mesh, pos, mat)

func _solid(parent: Node3D, shape: Shape3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)

func _solid_box(size: Vector3, pos: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_solid(self, shape, pos)

func _solid_cylinder(radius: float, height: float, pos: Vector3) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	_solid(self, shape, pos)

# --- දර්ශනයේ කොටස් ---

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.025, 0.045, 0.105)
	sky_mat.sky_horizon_color = Color(0.32, 0.19, 0.15)
	sky_mat.ground_bottom_color = Color(0.025, 0.035, 0.045)
	sky_mat.ground_horizon_color = Color(0.16, 0.12, 0.10)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.38, 0.34)
	env.ambient_light_energy = 1.05
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var env_node := WorldEnvironment.new()
	env_node.environment = env
	add_child(env_node)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-38, -28, 0)
	moon.light_color = Color(0.62, 0.72, 1.0)
	moon.light_energy = 1.45
	moon.shadow_enabled = true
	add_child(moon)

func _build_platform() -> void:
	_box(self, Vector3(34, 0.8, 34), Vector3(0, GROUND_TOP - 0.4, 0), _material(Color(0.17, 0.14, 0.12), 0.9))
	_solid_box(Vector3(34, 0.8, 34), Vector3(0, GROUND_TOP - 0.4, 0))

	# ඇළ දාරයක් ඇති වේදිකාව, එවිට ක්‍රීඩකයාට ඕනෑම පැත්තකින් ඉහළට ඇවිදිය හැක.
	var height := PLATFORM_TOP - GROUND_TOP
	_cylinder(self, PLATFORM_BOTTOM_RADIUS, height, Vector3(0, GROUND_TOP + height * 0.5, 0), _material(Color(0.34, 0.27, 0.21), 0.85), PLATFORM_TOP_RADIUS, 64)
	var points := PackedVector3Array()
	for i in 64:
		var a := TAU * i / 64.0
		var dir := Vector3(cos(a), 0, sin(a))
		points.append(dir * PLATFORM_BOTTOM_RADIUS + Vector3(0, GROUND_TOP, 0))
		points.append(dir * PLATFORM_TOP_RADIUS + Vector3(0, PLATFORM_TOP, 0))
	var hull := ConvexPolygonShape3D.new()
	hull.points = points
	_solid(self, hull, Vector3.ZERO)

	var gold := _material(Color(0.72, 0.46, 0.16), 0.3, 0.72)
	for radius in [7.7, 4.2, 3.6]:
		var ring := _ring(self, radius - 0.12, radius, Vector3(0, PLATFORM_TOP, 0), gold)
		ring.scale.y = 0.25

func _build_pillars() -> void:
	var gold := _material(Color(0.72, 0.46, 0.16), 0.3, 0.72)
	var stone := _material(Color(0.22, 0.19, 0.17), 0.92)
	var stone_light := _material(Color(0.38, 0.30, 0.22), 0.82)
	for i in 8:
		# අඩ පියවරක් කරකවා ඇත: දොරටුවෙන් තොටිල්ල දක්වා මාවත විවෘතයි.
		var angle := TAU * (i + 0.5) / 8.0
		var x := cos(angle) * 6.1
		var z := sin(angle) * 6.1
		_cylinder(self, 0.82, 0.42, Vector3(x, 0.48, z), stone_light)
		_cylinder(self, 0.66, 0.13, Vector3(x, 0.78, z), gold)
		_cylinder(self, 0.52, 4.4, Vector3(x, 3.02, z), stone)
		_solid_cylinder(0.84, 5.0, Vector3(x, PLATFORM_TOP + 2.5, z))
		for band in 5:
			_cylinder(self, 0.57, 0.09, Vector3(x, 1.35 + band * 0.72, z), stone_light)
		_cylinder(self, 0.88, 0.38, Vector3(x, 5.32, z), gold)
		_cylinder(self, 0.72, 0.24, Vector3(x, 5.62, z), stone_light)

	_cylinder(self, 7.1, 0.48, Vector3(0, 5.95, 0), _material(Color(0.075, 0.065, 0.06), 0.96), 6.45, 48)
	_cylinder(self, 7.2, 0.12, Vector3(0, 6.22, 0), gold, -1.0, 48)
	_cylinder(self, 2.6, 0.18, Vector3(0, 6.08, 0), _material(Color(1.0, 0.72, 0.28), 0.28, 0.5), 2.25)

func _build_cradle() -> void:
	var gold := _material(Color(0.72, 0.46, 0.16), 0.3, 0.72)
	var stone_light := _material(Color(0.38, 0.30, 0.22), 0.82)
	var cloth := _material(Color(0.42, 0.075, 0.065), 0.88)
	var z := CRADLE.z
	_box(self, Vector3(4.6, 0.46, 3.6), Vector3(0, 0.51, z), stone_light)
	_box(self, Vector3(3.6, 0.12, 2.6), Vector3(0, 0.80, z), cloth)
	_box(self, Vector3(2.45, 0.32, 1.3), Vector3(0, 1.02, z), gold)
	_box(self, Vector3(2.15, 0.16, 1.05), Vector3(0, 1.24, z), cloth)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.18, 0.62, 1.35), Vector3(side * 1.18, 1.42, z), gold)
		_box(self, Vector3(2.45, 0.34, 0.12), Vector3(0, 1.30, z + side * 0.62), gold)
	# කුඩා රාවණා
	var skin := _material(Color(0.62, 0.38, 0.25), 0.8)
	_sphere(self, 0.26, Vector3(0.1, 1.42, z), _material(Color(0.93, 0.86, 0.7), 0.9), Vector3(1.7, 0.75, 1.0))
	_sphere(self, 0.19, Vector3(-0.5, 1.48, z), skin)
	_sphere(self, 0.17, Vector3(-0.57, 1.55, z), _material(Color(0.08, 0.06, 0.06), 0.9), Vector3(1.0, 0.8, 1.05))
	_solid_box(Vector3(4.7, 1.8, 3.7), Vector3(0, PLATFORM_TOP + 0.9, z))

	birth_light = OmniLight3D.new()
	birth_light.position = Vector3(0, 2.3, z)
	birth_light.light_color = Color(1.0, 0.62, 0.3)
	birth_light.light_energy = 3.2
	birth_light.omni_range = 11.0
	add_child(birth_light)

func _build_lamps() -> void:
	var gold := _material(Color(0.72, 0.46, 0.16), 0.3, 0.72)
	var flame := _material(Color(1.0, 0.45, 0.08), 0.25)
	flame.emission_enabled = true
	flame.emission = Color(1.0, 0.4, 0.05)
	flame.emission_energy_multiplier = 2.0
	for i in 4:
		var angle := TAU * i / 4.0 + PI / 4.0
		var p := Vector3(cos(angle) * 4.8, PLATFORM_TOP, sin(angle) * 4.8)
		_cylinder(self, 0.3, 0.1, p + Vector3(0, 0.05, 0), gold)
		_cylinder(self, 0.09, 0.72, p + Vector3(0, 0.45, 0), gold)
		_cylinder(self, 0.14, 0.14, p + Vector3(0, 0.86, 0), gold, 0.36)
		_sphere(self, 0.13, p + Vector3(0, 1.08, 0), flame, Vector3(0.8, 1.6, 0.8))
		_solid_cylinder(0.36, 1.3, p + Vector3(0, 0.65, 0))
		var fire := OmniLight3D.new()
		fire.position = p + Vector3(0, 1.2, 0)
		fire.light_color = Color(1.0, 0.45, 0.15)
		fire.light_energy = 1.35
		fire.omni_range = 5.0
		add_child(fire)
		_fires.append(fire)

func _build_landscape() -> void:
	var dark := _material(Color(0.075, 0.065, 0.06), 0.96)
	var mist := _material(Color(0.12, 0.13, 0.17), 1.0)
	for i in 7:
		var x := (i - 3) * 5.5
		var mountain := _cylinder(self, 4.2 + i % 3, 8.0 + (i % 3) * 2.0, Vector3(x, 1.2, -21.0), dark, 0.2)
		mountain.rotation.z = deg_to_rad((i % 2) * 5 - 2)
		_sphere(self, 4.0, Vector3(x, 0.3, -18.5), mist, Vector3(1.8, 0.35, 0.7))

func _build_gate() -> void:
	var gold := _material(Color(0.72, 0.46, 0.16), 0.3, 0.72)
	var gold_light := _material(Color(1.0, 0.72, 0.28), 0.28, 0.5)
	var stone_light := _material(Color(0.38, 0.30, 0.22), 0.82)
	_box(self, Vector3(8.4, 0.55, 0.65), Vector3(0, 4.65, 9.4), gold)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.45, 4.6, 0.45), Vector3(side * 3.9, 2.15, 9.4), stone_light)
		_solid_box(Vector3(0.5, 4.6, 0.5), Vector3(side * 3.9, 2.15, 9.4))
		_cylinder(self, 0.7, 0.55, Vector3(side * 3.0, 0.12, 10.2), stone_light)
		_sphere(self, 0.55, Vector3(side * 3.0, 0.85, 10.2), gold, Vector3(0.9, 1.2, 0.8))
		_sphere(self, 0.34, Vector3(side * 3.0, 1.62, 10.3), gold_light, Vector3(1.0, 0.9, 0.85))
		_solid_cylinder(0.72, 2.2, Vector3(side * 3.0, 0.95, 10.2))

func _build_boundaries() -> void:
	# භූමියේ කෙළවරින් පහළට වැටීම වළක්වන නොපෙනෙන බිත්ති.
	for side in [-1.0, 1.0]:
		_solid_box(Vector3(0.5, 6.0, 34.0), Vector3(side * 16.75, 2.8, 0))
		_solid_box(Vector3(34.0, 6.0, 0.5), Vector3(0, 2.8, side * 16.75))

# --- චරිත ---

func _build_people() -> void:
	_person(Vector3(-2.7, PLATFORM_TOP, -1.8), 0.4, Color(0.55, 0.09, 0.14), Color(0.92, 0.72, 0.32), false)
	_person(Vector3(2.7, PLATFORM_TOP, -1.8), -0.4, Color(0.62, 0.4, 0.16), Color(0.72, 0.6, 0.42), true)

func _person(pos: Vector3, turn: float, robe: Color, ornament: Color, sage: bool) -> void:
	var g := Node3D.new()
	g.position = pos
	g.rotation.y = turn
	add_child(g)
	_people.append(g)

	var robe_mat := _material(robe, 0.8)
	var skin := _material(Color(0.6, 0.36, 0.23), 0.8)
	var hair := _material(Color(0.42, 0.4, 0.38) if sage else Color(0.07, 0.05, 0.05), 0.9)
	var ornament_mat := _material(ornament, 0.32, 0.6)
	var eye := _material(Color(0.05, 0.03, 0.02), 0.4)

	_cylinder(g, 0.46, 1.08, Vector3(0, 0.54, 0), robe_mat, 0.24)
	_ring(g, 0.22, 0.29, Vector3(0, 1.07, 0), ornament_mat)
	_cylinder(g, 0.22, 0.56, Vector3(0, 1.34, 0), skin if sage else robe_mat, 0.3)
	_sphere(g, 0.3, Vector3(0, 1.6, 0), skin if sage else robe_mat, Vector3(1.0, 0.45, 0.75))
	var sash := _box(g, Vector3(0.12, 0.74, 0.04), Vector3(0.02, 1.34, 0.27), ornament_mat)
	sash.rotation.z = -0.5
	_cylinder(g, 0.08, 0.16, Vector3(0, 1.72, 0), skin)
	_sphere(g, 0.2, Vector3(0, 1.92, 0), skin, Vector3(1.0, 1.12, 1.0))
	_sphere(g, 0.215, Vector3(0, 1.98, -0.05), hair)
	for x in [-0.07, 0.07]:
		_sphere(g, 0.024, Vector3(x, 1.94, 0.188), eye)
	for side in [-1.0, 1.0]:
		var arm := _cylinder(g, 0.06, 0.66, Vector3(side * 0.35, 1.3, 0), skin, 0.08)
		arm.rotation.z = side * 0.16
		_sphere(g, 0.072, Vector3(side * 0.41, 0.94, 0), skin)
		_ring(g, 0.055, 0.085, Vector3(side * 0.39, 1.04, 0), ornament_mat)
	_ring(g, 0.12, 0.16, Vector3(0, 1.64, 0.05), ornament_mat).rotation.x = 0.35

	if sage:
		_sphere(g, 0.11, Vector3(0, 2.22, -0.04), hair)
		var beard := _cylinder(g, 0.02, 0.36, Vector3(0, 1.66, 0.18), hair, 0.13)
		beard.rotation.x = -0.12
	else:
		_sphere(g, 0.12, Vector3(0, 1.93, -0.25), hair)
		_cylinder(g, 0.17, 0.16, Vector3(0, 2.18, -0.02), ornament_mat, 0.1)
		_sphere(g, 0.05, Vector3(0, 2.3, -0.02), ornament_mat)

	var shape := CylinderShape3D.new()
	shape.radius = 0.45
	shape.height = 2.0
	_solid(self, shape, pos + Vector3(0, 1.0, 0))
