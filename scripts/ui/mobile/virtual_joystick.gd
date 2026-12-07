extends Control
class_name CyberVirtualJoystick

## Multi-touch qo'llab-quvvatlaydigan Cyberpunk Virtual Joystick.
## Android ScreenTouch va Windows Mobile Preview sichqoncha sinovi bilan ishlaydi.

@export var max_radius: float = 74.0
@export var deadzone: float = 0.15
@export var hit_margin: float = 20.0
@export var base_color: Color = Color(0.0, 0.941176, 1.0, 0.28)
@export var ring_color: Color = Color(0.0, 0.941176, 1.0, 0.85)
@export var knob_color: Color = Color(0.0, 0.941176, 1.0, 0.95)

var _touch_index: int = -1
var _mouse_active: bool = false
var _knob_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_update_pivot()
	resized.connect(_update_pivot)


func _update_pivot() -> void:
	pivot_offset = Vector2(0.0, size.y)


func force_release() -> void:
	if _touch_index != -1 or _mouse_active or not _knob_offset.is_zero_approx():
		_reset_stick()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_stick()


func _exit_tree() -> void:
	_reset_stick()


func _is_point_in_hit_area(global_pos: Vector2) -> bool:
	var g_scale: float = maxf(get_global_transform().get_scale().x, 0.1)
	return get_global_rect().grow(hit_margin * g_scale).has_point(global_pos)


func _input(event: InputEvent) -> void:
	if has_node("/root/MobileInputManager") and not MobileInputManager.can_resume_gameplay():
		force_release()
		return
	if not is_visible_in_tree():
		if _touch_index != -1 or _mouse_active:
			_reset_stick()
		return

	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and not touch.canceled:
			if _touch_index == -1 and not _mouse_active and _is_point_in_hit_area(touch.position):
				_touch_index = touch.index
				_update_stick_from_global_pos(touch.position)
				get_viewport().set_input_as_handled()
		elif touch.index == _touch_index:
			_reset_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index:
			_update_stick_from_global_pos(drag.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _touch_index == -1 and _is_point_in_hit_area(mb.position):
					_mouse_active = true
					_update_stick_from_global_pos(mb.position)
					get_viewport().set_input_as_handled()
			elif _mouse_active:
				_reset_stick()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if _mouse_active:
			_update_stick_from_global_pos(mm.position)
			get_viewport().set_input_as_handled()


func _update_stick_from_global_pos(global_pos: Vector2) -> void:
	var xform: Transform2D = get_global_transform()
	var center: Vector2 = xform * (size * 0.5)
	var delta: Vector2 = global_pos - center
	var global_scale_x: float = xform.get_scale().x
	if global_scale_x <= 0.1:
		global_scale_x = 1.0
	var scaled_radius: float = max_radius * global_scale_x
	if scaled_radius <= 1.0:
		scaled_radius = max_radius

	if delta.length() > scaled_radius:
		delta = delta.normalized() * scaled_radius

	_knob_offset = delta / global_scale_x
	var norm_x: float = clampf(delta.x / scaled_radius, -1.0, 1.0)
	if absf(norm_x) < deadzone:
		norm_x = 0.0

	MobileInputManager.set_move_axis(norm_x)
	queue_redraw()


func _reset_stick() -> void:
	_touch_index = -1
	_mouse_active = false
	_knob_offset = Vector2.ZERO
	MobileInputManager.set_move_axis(0.0)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	draw_circle(center, max_radius, Color(0.03, 0.05, 0.12, 0.48))
	draw_arc(center, max_radius, 0.0, TAU, 44, ring_color, 3.0)
	draw_arc(center, max_radius * 0.54, 0.0, TAU, 32, base_color, 1.8)

	# Chap/o'ng yo'nalish belgilari
	draw_line(center + Vector2(-max_radius + 12, 0), center + Vector2(-max_radius + 22, -7), ring_color, 2.5)
	draw_line(center + Vector2(-max_radius + 12, 0), center + Vector2(-max_radius + 22, 7), ring_color, 2.5)
	draw_line(center + Vector2(max_radius - 12, 0), center + Vector2(max_radius - 22, -7), ring_color, 2.5)
	draw_line(center + Vector2(max_radius - 12, 0), center + Vector2(max_radius - 22, 7), ring_color, 2.5)

	# Tugma (knob)
	var knob_pos: Vector2 = center + _knob_offset
	draw_circle(knob_pos, 28.0, Color(0.0, 0.941176, 1.0, 0.34))
	draw_arc(knob_pos, 28.0, 0.0, TAU, 28, knob_color, 2.8)
	draw_circle(knob_pos, 9.0, Color(1.0, 0.0, 0.498039, 0.92))
