extends Control
class_name MobileActionButton

## Multi-touch qo'llab-quvvatlaydigan Cyberpunk sensorli harakat tugmasi.
## Cooldown, Energy yetishmasligi va bosilish animatsiyasini ko'rsatadi.

signal button_tapped

@export var action_name: StringName = &""
@export var label_text: String = "ACT"
@export var accent_color: Color = Color(0.0, 0.941176, 1.0, 0.95)
@export var radius: float = 40.0
@export var hit_margin: float = 10.0
@export var enable_drag_aim: bool = false
@export var drag_aim_deadzone: float = 10.0
@export var drag_aim_max_radius: float = 60.0

var _touch_index: int = -1
var _mouse_active: bool = false
var _is_pressed: bool = false
var _cooldown_ratio: float = 0.0 # 0 = tayyor, 1 = to'liq cooldown
var _resource_available: bool = true
var _press_start_pos: Vector2 = Vector2.ZERO
var _drag_aim_offset: Vector2 = Vector2.ZERO
var _is_drag_aiming: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_update_pivot()
	resized.connect(_update_pivot)


func _update_pivot() -> void:
	pivot_offset = size * 0.5


func force_release() -> void:
	if _touch_index != -1 or _mouse_active or _is_pressed:
		_release()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if _is_pressed or _touch_index != -1 or _mouse_active:
			_release()


func _exit_tree() -> void:
	_release()


func set_cooldown_ratio(ratio: float) -> void:
	var clamped: float = clampf(ratio, 0.0, 1.0)
	if not is_equal_approx(_cooldown_ratio, clamped):
		_cooldown_ratio = clamped
		queue_redraw()


func set_resource_available(available: bool) -> void:
	if _resource_available != available:
		_resource_available = available
		queue_redraw()


func _is_point_in_hit_area(global_pos: Vector2) -> bool:
	var g_scale: float = maxf(get_global_transform().get_scale().x, 0.1)
	return get_global_rect().grow(hit_margin * g_scale).has_point(global_pos)


func _input(event: InputEvent) -> void:
	if has_node("/root/MobileInputManager") and not MobileInputManager.can_resume_gameplay():
		force_release()
		return
	if not is_visible_in_tree():
		if _is_pressed or _touch_index != -1 or _mouse_active:
			_release()
		return

	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and not touch.canceled:
			if _touch_index == -1 and not _mouse_active and _is_point_in_hit_area(touch.position):
				_touch_index = touch.index
				_press_start_pos = touch.position
				_press()
				get_viewport().set_input_as_handled()
		elif touch.index == _touch_index:
			_release()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if enable_drag_aim and _is_pressed and drag.index == _touch_index:
			_update_drag_aim(drag.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _touch_index == -1 and _is_point_in_hit_area(mb.position):
					_mouse_active = true
					_press_start_pos = mb.position
					_press()
					get_viewport().set_input_as_handled()
			elif _mouse_active:
				_release()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if enable_drag_aim and _is_pressed and _mouse_active:
			_update_drag_aim(mm.position)
			get_viewport().set_input_as_handled()


func _press() -> void:
	if _is_pressed:
		return
	_is_pressed = true
	scale = Vector2(0.9, 0.9)
	if not action_name.is_empty():
		MobileInputManager.set_action_pressed(action_name, true)
	button_tapped.emit()
	queue_redraw()


func _update_drag_aim(global_pos: Vector2) -> void:
	var g_scale: float = maxf(get_global_transform().get_scale().x, 0.1)
	var delta: Vector2 = global_pos - _press_start_pos
	var dead_px: float = drag_aim_deadzone * g_scale
	var max_px: float = maxf(drag_aim_max_radius * g_scale, dead_px + 1.0)
	if delta.length() >= dead_px:
		_is_drag_aiming = true
		var clamped_len: float = minf(delta.length(), max_px) / max_px
		_drag_aim_offset = delta.normalized() * (clamped_len * minf(radius * 0.72, drag_aim_max_radius))
		MobileInputManager.set_manual_aim_direction(delta.normalized())
	elif _is_drag_aiming:
		_is_drag_aiming = false
		_drag_aim_offset = Vector2.ZERO
		if has_node("/root/MobileInputManager"):
			MobileInputManager.clear_manual_aim()
	queue_redraw()


func _release() -> void:
	_touch_index = -1
	_mouse_active = false
	_is_drag_aiming = false
	_drag_aim_offset = Vector2.ZERO
	if enable_drag_aim and has_node("/root/MobileInputManager"):
		MobileInputManager.clear_manual_aim()
	if not _is_pressed:
		queue_redraw()
		return
	_is_pressed = false
	scale = Vector2.ONE
	if not action_name.is_empty():
		MobileInputManager.set_action_pressed(action_name, false)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var draw_col: Color = accent_color if _resource_available else Color(0.45, 0.48, 0.58, 0.65)
	var fill_alpha: float = 0.42 if _is_pressed else 0.22

	draw_circle(center, radius, Color(0.04, 0.06, 0.14, 0.65))
	draw_circle(center, radius - 3.0, Color(draw_col.r, draw_col.g, draw_col.b, fill_alpha))
	draw_arc(center, radius, 0.0, TAU, 32, draw_col, 2.5)

	if _cooldown_ratio > 0.01:
		draw_arc(center, radius - 4.0, -PI * 0.5, -PI * 0.5 + TAU * _cooldown_ratio, 24, Color(1.0, 0.0, 0.498039, 0.85), 3.5)

	if enable_drag_aim and _is_drag_aiming:
		var pip_pos: Vector2 = center + _drag_aim_offset
		draw_line(center, pip_pos, Color(0.0, 0.941176, 1.0, 0.9), 2.0)
		draw_circle(pip_pos, 5.5, Color(0.0, 0.941176, 1.0, 0.95))

	var font: Font = ThemeDB.fallback_font
	var font_size: int = 15 if (radius >= 41.0 and label_text.length() <= 5) else (13 if label_text.length() <= 5 else 12)
	var text_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	draw_string(font, center - Vector2(text_size.x * 0.5, -text_size.y * 0.32), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.95, 0.99, 1.0, 0.95 if _resource_available else 0.5))
