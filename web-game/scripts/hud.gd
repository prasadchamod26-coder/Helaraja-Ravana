extends CanvasLayer
## තිරයේ පෙළ, දෙබස් පැනලය සහ joystick එක.

## පැනලයේ බොත්තමක් එබූ විට.
signal chosen(index: int)
signal voice_requested

const FONT := preload("res://fonts/NotoSansSinhala-Regular.ttf")
const JoystickScript = preload("res://scripts/joystick.gd")
const GOLD := Color(1.0, 0.8, 0.42)
const CREAM := Color(0.95, 0.91, 0.83)

var root: Control
var header: Label
var objective: Label
var hint: Label
var panel: PanelContainer
var title_label: Label
var body_label: Label
var buttons: HFlowContainer
var joystick: Control
var _panel_at_bottom := false

func _ready() -> void:
	layer = 10
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)

	header = _label(16, GOLD)
	header.text = "හෙළරජ රාවණා  |  අදියර 01 - රාවණාගේ උපත"
	objective = _label(16, CREAM)
	hint = _label(13, Color(0.86, 0.82, 0.74))

	joystick = JoystickScript.new()
	root.add_child(joystick)
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 18.0
	joystick.offset_right = 158.0
	joystick.offset_top = -172.0
	joystick.offset_bottom = -32.0
	joystick.visible = false

	panel = PanelContainer.new()
	root.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_color_override("font_color", GOLD)
	content.add_child(title_label)
	body_label = Label.new()
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 17)
	content.add_child(body_label)
	buttons = HFlowContainer.new()
	buttons.alignment = FlowContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("h_separation", 10)
	buttons.add_theme_constant_override("v_separation", 10)
	content.add_child(buttons)
	panel.visible = false

	root.resized.connect(_layout)
	_layout()

## මැද විශාල කාඩ් එකක් (ආරම්භය / අවසානය).
func show_card(title: String, body: String, captions: Array) -> void:
	_show(title, body, captions, false, 30, false)

## පහළින් චරිත දෙබසක්.
func show_line(speaker: String, text: String, can_speak: bool) -> void:
	_show(speaker, text, ["ඊළඟට"], true, 19, can_speak)

func hide_panel() -> void:
	panel.visible = false

func _show(title: String, body: String, captions: Array, at_bottom: bool, title_size: int, can_speak: bool) -> void:
	_panel_at_bottom = at_bottom
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", title_size)
	body_label.text = body
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()
	if can_speak:
		var voice := _button("දෙබස අසන්න")
		voice.pressed.connect(func(): voice_requested.emit())
	for i in captions.size():
		var button := _button(captions[i])
		button.pressed.connect(func(): chosen.emit(i), CONNECT_DEFERRED)
		if i == 0:
			button.grab_focus.call_deferred()
	panel.visible = true
	_layout()

func _button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(150, 48)
	buttons.add_child(button)
	return button

func _label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", 5)
	root.add_child(label)
	return label

func _layout() -> void:
	if panel == null:
		return
	var width := root.size.x
	var top := 10.0
	for label: Label in [header, objective, hint]:
		label.position = Vector2(12, top)
		label.size = Vector2(width - 24, 0)
		top += 30.0 if label != objective else 28.0

	var panel_width := minf(620.0, width - 24.0)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0 if _panel_at_bottom else 0.5
	panel.anchor_bottom = panel.anchor_top
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN if _panel_at_bottom else Control.GROW_DIRECTION_BOTH
	panel.offset_left = -panel_width * 0.5
	panel.offset_right = panel_width * 0.5
	panel.offset_top = -16.0 if _panel_at_bottom else 0.0
	panel.offset_bottom = panel.offset_top

func _make_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font = FONT
	theme.default_font_size = 17
	theme.set_stylebox("panel", "PanelContainer", _box_style(Color(0.035, 0.028, 0.022, 0.92), 16, 18))
	theme.set_stylebox("normal", "Button", _box_style(Color(0.17, 0.13, 0.075, 0.96), 12, 10))
	theme.set_stylebox("hover", "Button", _box_style(Color(0.27, 0.2, 0.1, 0.98), 12, 10))
	theme.set_stylebox("pressed", "Button", _box_style(Color(0.46, 0.32, 0.11, 1.0), 12, 10))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		theme.set_color(state, "Button", Color(1.0, 0.89, 0.64))
	theme.set_color("font_color", "Label", CREAM)
	return theme

func _box_style(color: Color, radius: int, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.72, 0.5, 0.2, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	return style
