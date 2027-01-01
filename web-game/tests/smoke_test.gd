extends SceneTree
## ස්වයංක්‍රීය පරීක්ෂාව:
##   godot --headless --path web-game --fixed-fps 60 --script res://tests/smoke_test.gd

var failures := 0
var main: Node3D

func _initialize() -> void:
	_run()

func _check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		failures += 1

func _frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func _press_continue() -> void:
	var list: Array = main.hud.buttons.get_children()
	list[0].pressed.emit()
	await _frames(3)

func _walk(seconds: float) -> void:
	Input.action_press("move_forward")
	await _frames(int(seconds * 60))
	Input.action_release("move_forward")
	await _frames(20)

func _run() -> void:
	_check_glyphs()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(10)
	var player: CharacterBody3D = main.player
	var start := player.position
	await _walk(1.0)
	_check(Vector2(player.position.x - start.x, player.position.z - start.z).length() < 0.05, "ආරම්භක තිරයේදී player හොල්ලන්න බැහැ")

	await _press_continue()
	await _press_continue()
	await _press_continue()
	await _frames(240)
	for i in 3:
		await _press_continue()
	_check(player.controls_enabled, "උපත් දර්ශනයෙන් පසු පාලනය ලැබෙනවා")

	# Touch drag එකක් එක වරක් පමණක් කැමරාව හරවනවාද?
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Vector2(900, 300)
	Input.parse_input_event(touch)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(1000, 300)
	# Events එන්නේ window pixel වලින්; තිර පරිමාණයෙන් ගුණ කළ විට තර්කානුකූල 100 ක් ලැබේ.
	drag.relative = Vector2(100, 0) * root.content_scale_factor
	Input.parse_input_event(drag)
	await _frames(3)
	var turned := absf(player.rotation.y)
	_check(absf(turned - 100 * player.TOUCH_SENSITIVITY) < 0.01, "drag එකෙන් නිවැරදි ප්‍රමාණයට කැරකෙනවා (%.3f)" % turned)
	touch.pressed = false
	Input.parse_input_event(touch)
	player.rotation.y = 0.0

	await _walk(4.0)
	_check(player.position.y > 0.2, "වේදිකාවට නගිනවා (y=%.2f)" % player.position.y)
	_check(not player.controls_enabled and main.hud.panel.visible, "තොටිල්ලට ළඟා වූ විට කතාව ඉදිරියට යනවා (z=%.2f)" % player.position.z)
	for i in 3:
		await _press_continue()
	await _press_continue()
	_check(player.controls_enabled and not main.hud.panel.visible, "අවසානයේ නිදහසේ ඇවිදිය හැක")

	player.rotation.y = PI / 2.0
	player.position = Vector3(-12, 0, 8)
	await _walk(4.0)
	_check(player.position.x > -16.6 and player.position.y > -0.5, "භූමියෙන් පිටතට වැටෙන්නේ නැහැ (x=%.2f)" % player.position.x)

	print("failures: %d" % failures)
	quit(1 if failures > 0 else 0)

## Script වල ඇති සෑම අකුරක්ම font එකේ තිබිය යුතුයි, නැත්නම් web එකේ කොටු පෙනේ.
func _check_glyphs() -> void:
	var font: FontFile = load("res://fonts/NotoSansSinhala-Regular.ttf")
	var missing := {}
	var strings := RegEx.create_from_string("\"([^\"\\n]*)\"")
	for name in ["main", "hud"]:
		var source := FileAccess.get_file_as_string("res://scripts/%s.gd" % name)
		for found in strings.search_all(source):
			var text := found.get_string(1).replace("\\n", "")
			for i in text.length():
				var code := text.unicode_at(i)
				if code != 0x200D and not font.has_char(code):
					missing[String.chr(code)] = true
	_check(missing.is_empty(), "font එකේ සියලු අකුරු තිබෙනවා %s" % str(missing.keys()))
