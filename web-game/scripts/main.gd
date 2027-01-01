extends Node3D
## කතාවේ ගලායාම: ආරම්භය -> උපත -> තොටිල්ල වෙත ගමන -> ළමා කාලය.

const WorldScript = preload("res://scripts/world.gd")
const PlayerScript = preload("res://scripts/player.gd")
const HudScript = preload("res://scripts/hud.gd")

signal reached_cradle

const CRADLE_REACH := 3.3

const BEFORE_BIRTH := [
	["කථකයා", "පුරාණ ලංකාවේ, මහා කඳු වැටියකින් වට වූ රන්වන් රාජධානියක..."],
	["කථකයා", "විශ්‍රවා මුනිවරයාගේ සහ කෛකේසී කුමරියගේ පවුලට නව ජීවයක් එක්වන අද්භූත රාත්‍රියක් උදා විය."],
]
const AT_BIRTH := [
	["කෛකේසී", "ස්වාමීනි, අපේ දරුවාට බලය පමණක් නොව හොඳ සිතක් සහ නිවැරදි මඟ තෝරාගැනීමේ නුවණත් ලැබේවා."],
	["විශ්‍රවා මුනි", "කෛකේසී, ඔහුගේ ගමන ඔහුගේ තීරණවලින් හැඩගැසේවි. අප කළ යුත්තේ ඔහුට දැනුමත් කරුණාවත් උගන්වීමයි."],
	["කථකයා", "එසේ රාවණා උපත ලබයි. මේ උපතෙන් ඇරඹෙන්නේ බලය ගැන පමණක් නොව, දැනුම, පවුල, අභියෝග සහ තෝරාගැනීම් ගැනද කතාවකි."],
]
const CHILDHOOD := [
	["කථකයා", "වසර කිහිපයක් ගතවෙයි. කුඩා රාවණා දැන් කුතුහලයෙන් පිරුණු දරුවෙකි. කුම්භකර්ණ, විභීෂණ සහ ශූර්පණඛා ඔහුගේ ලෝකයේ කොටසක් වෙති."],
	["රාවණා", "මට මේ මාලිගාවෙන් පිටත ලෝකය දැකගන්න ඕනෑ. මට ඉගෙනගන්නත්, අලුත් දේ සොයාගන්නත් ඕනෑ."],
	["කෛකේසී", "එහෙනම් පුතේ, අදින් පටන් නුඹේ ඉගෙනීමේ ගමන ඇරඹේවා. ශක්තියට පෙර ප්‍රඥාව හඳුනාගන්න."],
]
## දුරකථනයේ සිංහල හඬක් ඇත්නම් භාවිතා වේ: [rate, pitch]
const VOICES := {
	"කථකයා": [0.78, 0.62],
	"කෛකේසී": [0.9, 1.22],
	"විශ්‍රවා මුනි": [0.72, 0.72],
	"රාවණා": [0.86, 0.98],
}

var world: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var portrait := false
var _seeking_cradle := false
var _born := false
var _line: Array = []

func _ready() -> void:
	_configure_input()
	world = WorldScript.new()
	add_child(world)
	player = PlayerScript.new()
	player.position = Vector3(0, 0, 12.0)
	add_child(player)
	hud = HudScript.new()
	add_child(hud)
	hud.joystick.moved.connect(func(value: Vector2): player.stick = value)
	hud.voice_requested.connect(_speak_line)
	get_window().size_changed.connect(_fit_screen)
	_fit_screen()
	world.cinematic_camera.current = true
	_run_story()

func _process(_delta: float) -> void:
	if _seeking_cradle:
		var offset: Vector3 = player.position - world.CRADLE
		if Vector2(offset.x, offset.z).length() < CRADLE_REACH:
			_seeking_cradle = false
			reached_cradle.emit()

func _run_story() -> void:
	hud.show_card("හෙළරජ රාවණා", "ස්වර්ණ ලංකාවේ උරුමය\n\nජනප්‍රවාදය සහ මනඃකල්පිතය ඇසුරින් නිර්මාණය කළ ත්‍රිමාණ වික්‍රමාන්විත කතාවක්.", ["කතාව ආරම්භ කරන්න"])
	await hud.chosen
	await _tell(BEFORE_BIRTH)

	await world.play_birth_cinematic(portrait)
	_born = true
	world.frame_cinematic(portrait)
	await _tell(AT_BIRTH)

	_give_control("අරමුණ: තොටිල්ල ළඟට යන්න")
	_seeking_cradle = true
	await reached_cradle
	_take_control()
	await _tell(CHILDHOOD)

	hud.show_card("අදියර 01 අවසන්", "රාවණාගේ ඉගෙනීමේ ගමන මෙතැන් සිට ඇරඹේ.", ["නිදහසේ ඇවිදින්න", "මුල සිට"])
	var choice: int = await hud.chosen
	if choice == 1:
		get_tree().reload_current_scene()
		return
	hud.hide_panel()
	_give_control("")

func _tell(lines: Array) -> void:
	for line in lines:
		_line = line
		hud.show_line(line[0], line[1], not _sinhala_voice().is_empty())
		await hud.chosen
		_stop_speaking()
	hud.hide_panel()

func _give_control(goal: String) -> void:
	var touch := DisplayServer.is_touchscreen_available()
	player.camera.current = true
	player.set_controls(true)
	hud.joystick.visible = touch
	hud.objective.text = goal
	hud.hint.text = "වම් පහළ රවුමෙන් ඇවිදින්න  |  තිරය අදිමින් වටපිට බලන්න" if touch else "WASD හෝ ඊතල: ඇවිදීම  |  ක්ලික් කර mouse එකෙන් බලන්න"

func _take_control() -> void:
	player.set_controls(false)
	hud.joystick.visible = false
	hud.objective.text = ""
	hud.hint.text = ""

## සිරස් දුරකථන තිර ඇතුළු ඕනෑම තිරයකට UI සහ කැමරා ගැළපීම.
func _fit_screen() -> void:
	var window := Vector2(get_window().size)
	if window.x < 1.0 or window.y < 1.0:
		return
	portrait = window.y > window.x
	var short_side := 430.0 if DisplayServer.is_touchscreen_available() else 720.0
	var factor := maxf(0.5, minf(window.x, window.y) / short_side)
	if not is_equal_approx(get_window().content_scale_factor, factor):
		get_window().content_scale_factor = factor
	player.camera.fov = 88.0 if portrait else 72.0
	if _born:
		world.frame_cinematic(portrait)

func _sinhala_voice() -> String:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return ""
	var voices := DisplayServer.tts_get_voices_for_language("si")
	return voices[0] if voices.size() > 0 else ""

func _speak_line() -> void:
	var voice := _sinhala_voice()
	if voice.is_empty() or _line.is_empty():
		return
	var profile: Array = VOICES.get(_line[0], VOICES["කථකයා"])
	DisplayServer.tts_speak(_line[1], voice, 80, profile[1], profile[0], 0, true)

func _stop_speaking() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()

func _configure_input() -> void:
	var keys := {
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
	}
	for action in keys:
		for key in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
