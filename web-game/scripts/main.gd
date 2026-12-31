extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
var player: CharacterBody3D
var story_panel: PanelContainer
var story_title: Label
var story_text: Label
var next_button: Button
var touch_pad: Control
var cinematic_camera: Camera3D
var birth_light: OmniLight3D
var story_step := -1
var story_lines := [
	"පුරාණ ලංකාවේ, මහා කඳු වැටියකින් වට වූ රන්වන් රාජධානියක...",
	"වෛශ්‍රවමුණිගේ පවුලට නව ජීවයක් එක්වන අද්භූත රාත්‍රියක් උදා විය.",
	"දස දිශාවම ආලෝකමත් කළ ඒ උපත, අනාගතයේ ලංකාවේ ඉරණම වෙනස් කරනු ඇත.",
	"මේ රාවණාගේ කතාවයි. ජනප්‍රවාදය සහ මනඃකල්පිතය එකට බැඳුණු වීර කාව්‍යයක ආරම්භයයි."
]

func _ready() -> void:
	_configure_input()
	_build_world()
	_create_player()
	_build_interface()
	_show_title()

func _configure_input() -> void:
	_add_key("move_forward", KEY_W)
	_add_key("move_forward", KEY_UP)
	_add_key("move_back", KEY_S)
	_add_key("move_back", KEY_DOWN)
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)

func _add_key(action: String, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _material(color: Color, roughness := 0.72, metallic := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = pos
	item.material_override = mat
	parent.add_child(item)
	return item

func _cylinder(parent: Node3D, name: String, radius: float, height: float, pos: Vector3, mat: Material, top_radius := -1.0) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 20
	item.mesh = mesh
	item.position = pos
	item.material_override = mat
	parent.add_child(item)
	return item

func _sphere(parent: Node3D, name: String, radius: float, pos: Vector3, mat: Material, scale := Vector3.ONE) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 20
	mesh.rings = 12
	item.mesh = mesh
	item.position = pos
	item.scale = scale
	item.material_override = mat
	parent.add_child(item)
	return item

func _add_box_collision(parent: Node3D, node_name: String, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)

func _add_cylinder_collision(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)

func _build_world() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.025, 0.045, 0.105)
	sky_mat.sky_horizon_color = Color(0.32, 0.19, 0.15)
	sky_mat.ground_bottom_color = Color(0.025, 0.035, 0.045)
	sky_mat.ground_horizon_color = Color(0.16, 0.12, 0.10)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.38, 0.34)
	env.ambient_light_energy = 1.05
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-38, -28, 0)
	moon.light_color = Color(0.62, 0.72, 1.0)
	moon.light_energy = 1.45
	moon.shadow_enabled = true
	add_child(moon)

	var gold := _material(Color(0.72, 0.46, 0.16), 0.3, 0.72)
	var gold_light := _material(Color(1.0, 0.72, 0.28), 0.28, 0.5)
	var stone := _material(Color(0.22, 0.19, 0.17), 0.92)
	var stone_light := _material(Color(0.38, 0.30, 0.22), 0.82)
	var dark := _material(Color(0.075, 0.065, 0.06), 0.96)
	var cloth := _material(Color(0.42, 0.075, 0.065), 0.88)
	var floor_mat := _material(Color(0.17, 0.14, 0.12), 0.9)

	_box(self, "පැරණි ගල් භූමිය", Vector3(34, 0.8, 34), Vector3(0, -0.55, 0), floor_mat)
	_add_box_collision(self, "භූමියේ ගැටුම් හැඩය", Vector3(34, 0.8, 34), Vector3(0, -0.55, 0))
	_cylinder(self, "චාරිත්‍ර වේදිකාව", 8.2, 0.55, Vector3(0, -0.08, 0), stone_light)
	_add_cylinder_collision(self, "චාරිත්‍ර වේදිකාවේ ගැටුම් හැඩය", 8.2, 0.55, Vector3(0, -0.08, 0))
	_cylinder(self, "රන් වටකුරු කැටයම", 7.75, 0.08, Vector3(0, 0.24, 0), gold)

	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var x := cos(angle) * 6.1
		var z := sin(angle) * 6.1
		_cylinder(self, "කැටයම් කුළුණු පාදම", 0.82, 0.42, Vector3(x, 0.48, z), stone_light)
		_cylinder(self, "කුළුණු රන් පටිය", 0.66, 0.13, Vector3(x, 0.78, z), gold)
		_cylinder(self, "ගල් කුළුණ", 0.52, 4.4, Vector3(x, 3.02, z), stone)
		_add_cylinder_collision(self, "කුළුණේ ගැටුම් හැඩය", 0.52, 4.4, Vector3(x, 3.02, z))
		for band in range(5):
			_cylinder(self, "කුළුණු කැටයම් වළල්ල", 0.57, 0.09, Vector3(x, 1.35 + float(band) * 0.72, z), stone_light)
		_cylinder(self, "කුළුණු මුදුන", 0.88, 0.38, Vector3(x, 5.32, z), gold)
		_cylinder(self, "මල් හැඩැති මුදුන", 0.72, 0.24, Vector3(x, 5.62, z), stone_light)

	_cylinder(self, "මහා වහලයේ වටකුරු පටි", 7.1, 0.48, Vector3(0, 5.95, 0), dark, 6.45)
	_cylinder(self, "වහල රන් අලංකාරය", 7.2, 0.12, Vector3(0, 6.22, 0), gold)
	_cylinder(self, "මධ්‍යම ගර්භය", 2.6, 0.18, Vector3(0, 6.08, 0), gold_light, 2.25)

	_box(self, "පූජා පඩිය", Vector3(4.6, 0.32, 3.6), Vector3(0, 0.62, -0.65), stone_light)
	_box(self, "රතු සේද ආවරණය", Vector3(3.6, 0.12, 2.6), Vector3(0, 0.84, -0.65), cloth)
	_box(self, "රන් තොටිල්ලේ පාදම", Vector3(2.45, 0.32, 1.3), Vector3(0, 1.05, -0.65), gold)
	_box(self, "තොටිල්ලේ රතු ඇතුළත", Vector3(2.15, 0.16, 1.05), Vector3(0, 1.28, -0.65), cloth)
	for side in [-1.0, 1.0]:
		_box(self, "තොටිල්ලේ කැටයම් පැත්ත", Vector3(0.18, 0.7, 1.35), Vector3(side * 1.18, 1.55, -0.65), gold)
		_box(self, "තොටිල්ලේ කෙළවර", Vector3(2.45, 0.62, 0.16), Vector3(0, 1.48, -0.65 + side * 0.58), gold)
	_sphere(self, "දේවීය උපත් ආලෝකය", 0.42, Vector3(0, 1.78, -0.65), _material(Color(1.0, 0.74, 0.28), 0.2, 0.1), Vector3(1.0, 0.7, 1.0))

	birth_light = OmniLight3D.new()
	birth_light.position = Vector3(0, 2.0, -0.65)
	birth_light.light_color = Color(1.0, 0.54, 0.2)
	birth_light.light_energy = 3.2
	birth_light.omni_range = 11.0
	add_child(birth_light)

	for i in range(4):
		var angle := TAU * float(i) / 4.0 + PI / 4.0
		var p := Vector3(cos(angle) * 4.8, 0.0, sin(angle) * 4.8)
		_cylinder(self, "පහන් පාදම", 0.38, 0.75, p + Vector3(0, 0.38, 0), gold)
		_sphere(self, "පහන් දැල්ල", 0.22, p + Vector3(0, 0.92, 0), _material(Color(1.0, 0.34, 0.06), 0.25), Vector3(0.7, 1.5, 0.7))
		var fire := OmniLight3D.new()
		fire.position = p + Vector3(0, 1.0, 0)
		fire.light_color = Color(1.0, 0.32, 0.08)
		fire.light_energy = 1.35
		fire.omni_range = 5.0
		add_child(fire)

	for i in range(7):
		var x := (float(i) - 3.0) * 5.5
		var mountain := _cylinder(self, "දුර කඳු වැටිය", 4.2 + float(i % 3), 8.0 + float(i % 3) * 2.0, Vector3(x, 1.2, -19.0), dark, 0.2)
		mountain.rotation.z = deg_to_rad(float((i % 2) * 5 - 2))
		_sphere(self, "කඳු පාමුල මීදුම", 4.0, Vector3(x, 0.3, -16.5), _material(Color(0.12, 0.13, 0.17), 1.0), Vector3(1.8, 0.35, 0.7))

	_box(self, "ප්‍රධාන දොර උඩ ගල් පටිය", Vector3(8.0, 0.55, 0.65), Vector3(0, 4.65, 8.0), gold)
	for side in [-1.0, 1.0]:
		_cylinder(self, "දොරටුවේ ආරක්ෂක පාදම", 0.8, 0.55, Vector3(side * 3.5, 0.25, 8.0), stone_light)
		_sphere(self, "සිංහ ආරක්ෂක රූපය", 0.72, Vector3(side * 3.5, 1.25, 8.0), gold, Vector3(0.9, 1.35, 0.8))
		_sphere(self, "ආරක්ෂක හිස", 0.42, Vector3(side * 3.5, 2.15, 8.0), gold_light, Vector3(1.0, 0.9, 0.8))

	# Separate camera for the birth scene before player control begins.
	cinematic_camera = Camera3D.new()
	cinematic_camera.name = "උපත් සිනමා කැමරාව"
	cinematic_camera.position = Vector3(0, 10.0, 20.0)
	cinematic_camera.fov = 62.0
	add_child(cinematic_camera)
	cinematic_camera.look_at(Vector3(0, 2.0, -0.65), Vector3.UP)
	cinematic_camera.current = true

func _create_player() -> void:
	player = PlayerScript.new()
	player.name = "රාවණාගේ දෘෂ්ටිය"
	player.position = Vector3(0, 0.0, 10.5)
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	add_child(player)
	# The player camera is created in _ready(), so select the cinematic camera after it.
	if cinematic_camera:
		cinematic_camera.current = true

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ui_theme := Theme.new()
	var sinhala_font := load("res://fonts/NotoSansSinhala-Regular.ttf") as Font
	if sinhala_font:
		ui_theme.default_font = sinhala_font
	root.theme = ui_theme
	layer.add_child(root)
	root.resized.connect(_layout_interface.bind(root))

	var top := Label.new()
	top.text = "හෙළරජ රාවණා     •     අදියර  01  /  රාජධානිය"
	top.position = Vector2(22, 18)
	top.add_theme_font_size_override("font_size", 18)
	top.add_theme_color_override("font_color", Color(1.0, 0.82, 0.48))
	root.add_child(top)

	story_panel = PanelContainer.new()
	story_panel.anchor_left = 0.5
	story_panel.anchor_top = 0.5
	story_panel.anchor_right = 0.5
	story_panel.anchor_bottom = 0.5
	story_panel.offset_left = -330
	story_panel.offset_top = -145
	story_panel.offset_right = 330
	story_panel.offset_bottom = 145
	story_panel.add_theme_stylebox_override("panel", _panel_style())
	root.add_child(story_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	story_panel.add_child(content)

	story_title = Label.new()
	story_title.text = "හෙළරජ රාවණා"
	story_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_title.add_theme_font_size_override("font_size", 34)
	story_title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.35))
	content.add_child(story_title)

	story_text = Label.new()
	story_text.text = "ස්වර්ණ ලංකාවේ උරුමය"
	story_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_text.add_theme_font_size_override("font_size", 19)
	story_text.add_theme_color_override("font_color", Color(0.94, 0.9, 0.82))
	content.add_child(story_text)

	next_button = Button.new()
	next_button.text = "කතාව ආරම්භ කරන්න"
	next_button.custom_minimum_size = Vector2(230, 54)
	next_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_button.add_theme_font_size_override("font_size", 18)
	next_button.pressed.connect(_on_story_button)
	content.add_child(next_button)

	var hint := Label.new()
	hint.text = "පරිගණකය: WASD / ඊතල  •  මූසිකය: බැලීම  •  දුරකථනය: තිරයේ දිශා බොත්තම්"
	hint.anchor_left = 0.5
	hint.anchor_top = 1.0
	hint.anchor_right = 0.5
	hint.anchor_bottom = 1.0
	hint.offset_left = -310
	hint.offset_top = -38
	hint.offset_right = 310
	hint.offset_bottom = -10
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.86, 0.82, 0.74))
	root.add_child(hint)

	touch_pad = _make_touch_controls(root)
	touch_pad.visible = false
	_layout_interface(root)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.028, 0.022, 0.94)
	style.border_color = Color(0.72, 0.48, 0.18, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	return style

func _make_touch_controls(root: Control) -> Control:
	var pad := Control.new()
	pad.anchor_left = 0.0
	pad.anchor_top = 1.0
	pad.anchor_right = 0.0
	pad.anchor_bottom = 1.0
	pad.offset_left = 18
	pad.offset_top = -178
	pad.offset_right = 190
	pad.offset_bottom = -14
	pad.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(pad)
	_touch_button(pad, "↑", Vector2(58, 0), "move_forward")
	_touch_button(pad, "↓", Vector2(58, 112), "move_back")
	_touch_button(pad, "←", Vector2(0, 56), "move_left")
	_touch_button(pad, "→", Vector2(116, 56), "move_right")
	return pad

func _touch_button(parent: Control, caption: String, pos: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.custom_minimum_size = Vector2(54, 54)
	button.add_theme_font_size_override("font_size", 24)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _show_title() -> void:
	story_title.text = "හෙළරජ රාවණා"
	story_text.text = "ස්වර්ණ ලංකාවේ උරුමය\n\nජනප්‍රවාදය සහ මනඃකල්පිතය ඇසුරින් නිර්මාණය කළ ත්‍රිමාණ වික්‍රමාන්විත කතාවක්."
	next_button.text = "කතාව ආරම්භ කරන්න"
	story_panel.visible = true
	story_step = -1

func _on_story_button() -> void:
	story_step += 1
	if story_step < story_lines.size():
		story_title.text = "අදියර 01  •  රාවණාගේ උපත"
		story_text.text = story_lines[story_step]
		next_button.text = "ඊළඟට"
	else:
		story_panel.visible = false
		_play_birth_cinematic()


func _layout_interface(root: Control) -> void:
	var viewport_size := root.size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var panel_width := minf(660.0, viewport_size.x - 28.0)
	var panel_height := minf(290.0, viewport_size.y - 120.0)
	story_panel.offset_left = -panel_width * 0.5
	story_panel.offset_right = panel_width * 0.5
	story_panel.offset_top = -panel_height * 0.5
	story_panel.offset_bottom = panel_height * 0.5
	var top_label := root.get_child(0) as Label
	if top_label:
		top_label.position = Vector2(14.0, 12.0)
		top_label.size = Vector2(maxf(120.0, viewport_size.x - 28.0), 30.0)
		top_label.add_theme_font_size_override("font_size", 15 if viewport_size.x < 600.0 else 18)
	var hint := root.get_child(root.get_child_count() - 2) as Label
	if hint:
		hint.offset_left = -minf(310.0, viewport_size.x * 0.46)
		hint.offset_right = minf(310.0, viewport_size.x * 0.46)
		hint.add_theme_font_size_override("font_size", 10 if viewport_size.x < 600.0 else 13)
	if touch_pad:
		touch_pad.offset_left = 12.0
		touch_pad.offset_top = -174.0
		touch_pad.offset_right = 184.0
		touch_pad.offset_bottom = -10.0

func _play_birth_cinematic() -> void:
	if cinematic_camera == null or birth_light == null:
		_finish_birth_cinematic()
		return
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(cinematic_camera, "position", Vector3(0.0, 3.1, 5.8), 3.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(cinematic_camera, "rotation", Vector3(deg_to_rad(-12.0), 0.0, 0.0), 3.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(cinematic_camera, "fov", 43.0, 3.2)
	tween.tween_property(birth_light, "light_energy", 5.0, 2.4)
	tween.chain().tween_interval(0.8)
	tween.tween_callback(_finish_birth_cinematic)

func _finish_birth_cinematic() -> void:
	if player and player.camera:
		player.camera.current = true
	if player:
		player.set_physics_process(true)
		player.set_process_unhandled_input(true)
	if touch_pad:
		touch_pad.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
