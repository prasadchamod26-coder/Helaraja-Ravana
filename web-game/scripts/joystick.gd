extends Control
## දුරකථන සඳහා ඇවිදීමේ joystick එක. ඇඟිල්ලක් මෙය අල්ලාගෙන සිටියදී
## තවත් ඇඟිල්ලකින් කැමරාව හැරවිය හැක.

signal moved(value: Vector2)

const RADIUS := 62.0
const KNOB_RADIUS := 26.0

var _finger := -1
var _knob := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func release() -> void:
	_finger = -1
	_knob = Vector2.ZERO
	moved.emit(Vector2.ZERO)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1 and get_global_rect().has_point(event.position):
			_finger = event.index
			_drag_to(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _finger:
			release()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == _finger:
		_drag_to(event.position)
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		release()

func _drag_to(point: Vector2) -> void:
	_knob = (point - get_global_rect().get_center()).limit_length(RADIUS)
	moved.emit(_knob / RADIUS)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS, Color(0.06, 0.05, 0.04, 0.5))
	draw_arc(center, RADIUS, 0.0, TAU, 48, Color(0.82, 0.62, 0.3, 0.85), 2.0, true)
	draw_circle(center + _knob, KNOB_RADIUS, Color(0.9, 0.72, 0.38, 0.85))
