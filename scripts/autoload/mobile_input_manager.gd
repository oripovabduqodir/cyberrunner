extends Node

## Mobil sensorli boshqaruv va yagona Application Lifecycle koordinatsiya menejeri (Autoload: MobileInputManager).
## Virtual Joystick/Action tugmalaridan keladigan kirishlarni Input Map ga xavfsiz uzatadi,
## Safe Area koordinata konvertatsiyasini keshlaydi hamda Android/Desktop lifecycle hodisalarini muvofiqlashtiradi.

signal safe_area_changed(margins: Dictionary)
signal lifecycle_state_changed(new_state: int, previous_state: int)
signal auto_pause_requested(reason: StringName)
signal touch_controls_reset_requested

enum AppLifecycleState {
	FOREGROUND_ACTIVE = 0,
	FOREGROUND_PAUSED = 1,
	BACKGROUND_SUSPENDED = 2,
	TRANSITIONING = 3,
	SHUTTING_DOWN = 4,
}

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")
const GAMEPLAY_RELEASE_ACTIONS: Array[StringName] = [
	&"move_left",
	&"move_right",
	&"jump",
	&"dash",
	&"fire",
	&"melee_attack",
	&"reload",
	&"pause",
]

var _pressed_actions: Dictionary = {}
var _virtual_move_axis: float = 0.0
var _is_joystick_active: bool = false
var _manual_aim_active: bool = false
var _manual_aim_dir: Vector2 = Vector2.RIGHT

var _has_safe_area_override: bool = false
var _override_safe_rect: Rect2i = Rect2i()
var _override_screen_size: Vector2i = Vector2i.ZERO
var _cached_safe_key: String = ""
var _cached_raw_margins: Dictionary = {"left": 0, "top": 0, "right": 0, "bottom": 0}

var _lifecycle_state: int = AppLifecycleState.FOREGROUND_ACTIVE
var _app_suspended: bool = false
var _app_has_focus: bool = true
var _user_paused: bool = false
var _lifecycle_paused: bool = false
var _is_transitioning: bool = false
var _is_shutting_down: bool = false
var _last_back_process_frame: int = -1
var _background_fps_throttled: bool = false
var _input_epoch: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var tree: SceneTree = get_tree()
	if tree != null:
		# Android Back tugmasi ilovani ogohlantirishsiz yopib yubormasligi uchun boshqaruvni o'zimizga olamiz.
		tree.set_quit_on_go_back(false)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)
	refresh_safe_area(true)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			_handle_application_paused()
		NOTIFICATION_APPLICATION_RESUMED:
			_handle_application_resumed()
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_handle_focus_lost()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			_handle_focus_gained()
		NOTIFICATION_WM_CLOSE_REQUEST:
			_handle_shutdown_request()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			call_deferred(&"_fallback_route_android_back_if_unhandled")
		NOTIFICATION_PAUSED:
			_clear_transient_inputs_and_hitstop(true)
			_recompute_lifecycle_state()
		NOTIFICATION_UNPAUSED:
			_user_paused = false
			_lifecycle_paused = false
			release_all_actions()
			_recompute_lifecycle_state()


func get_lifecycle_state() -> int:
	return _lifecycle_state


func is_background_suspended() -> bool:
	return _app_suspended


func has_app_focus() -> bool:
	return _app_has_focus


func is_user_paused() -> bool:
	return _user_paused


func is_lifecycle_paused() -> bool:
	return _lifecycle_paused


func is_transitioning() -> bool:
	return _is_transitioning


func is_shutting_down() -> bool:
	return _is_shutting_down


func can_resume_gameplay() -> bool:
	return not _app_suspended and not _is_shutting_down and not _is_transitioning


func get_input_epoch() -> int:
	return _input_epoch


func notify_user_pause_opened() -> void:
	_user_paused = true
	_recompute_lifecycle_state()


func notify_lifecycle_pause_opened() -> void:
	_lifecycle_paused = true
	_recompute_lifecycle_state()


func notify_pause_closed() -> void:
	_user_paused = false
	_lifecycle_paused = false
	release_all_actions()
	_recompute_lifecycle_state()


func set_transitioning(active: bool) -> void:
	_is_transitioning = active
	if active:
		release_all_actions()
	_recompute_lifecycle_state()


func sync_scene_lifecycle(scene_node: Node) -> void:
	if _is_shutting_down or scene_node == null or not is_instance_valid(scene_node):
		return
	refresh_safe_area(true)
	if _app_suspended or not _app_has_focus:
		_trigger_auto_pause_for_scene(scene_node, &"scene_loaded_while_inactive")
	_recompute_lifecycle_state()


func consume_android_back_event() -> bool:
	var frame: int = Engine.get_process_frames()
	if _last_back_process_frame == frame:
		return false
	_last_back_process_frame = frame
	return true


func _fallback_route_android_back_if_unhandled() -> void:
	var frame: int = Engine.get_process_frames()
	if _last_back_process_frame == frame:
		return
	var tree: SceneTree = get_tree()
	if tree == null or tree.current_scene == null or not is_instance_valid(tree.current_scene):
		return
	var cs: Node = tree.current_scene
	if cs.has_method(&"_handle_android_back"):
		if consume_android_back_event():
			cs.call(&"_handle_android_back")


func _handle_application_paused() -> void:
	if _is_shutting_down:
		return
	var already_suspended: bool = _app_suspended
	_app_suspended = true
	_clear_transient_inputs_and_hitstop(true)
	if not already_suspended:
		_apply_background_fps_throttle(true)
		if has_node("/root/AudioManager"):
			var am: Node = get_node("/root/AudioManager")
			if am.has_method("suspend_for_background"):
				am.call("suspend_for_background")
	_trigger_auto_pause_on_current_scene(&"application_paused")
	_recompute_lifecycle_state()


func _handle_application_resumed() -> void:
	if _is_shutting_down:
		return
	_app_suspended = false
	_apply_background_fps_throttle(false)
	release_all_actions()
	if has_node("/root/AudioManager"):
		var am: Node = get_node("/root/AudioManager")
		if am.has_method("resume_from_background"):
			am.call("resume_from_background")
	refresh_safe_area(true)
	# Eslatma: Gameplay PauseMenu foydalanuvchi Resume bosmaguncha OCHIQ QOLADI (avtomatik davom etmaydi).
	_recompute_lifecycle_state()


func _handle_focus_lost() -> void:
	if _is_shutting_down:
		return
	var had_focus: bool = _app_has_focus
	_app_has_focus = false
	_clear_transient_inputs_and_hitstop(true)
	if had_focus:
		_trigger_auto_pause_on_current_scene(&"focus_lost")
	_recompute_lifecycle_state()


func _handle_focus_gained() -> void:
	if _is_shutting_down:
		return
	_app_has_focus = true
	release_all_actions()
	refresh_safe_area(true)
	# Eslatma: Focus qaytganining o'zi _app_suspended ni bekor qilmaydi va pauzani yopmaydi.
	_recompute_lifecycle_state()


func _handle_shutdown_request() -> void:
	_is_shutting_down = true
	_clear_transient_inputs_and_hitstop(true)
	_apply_background_fps_throttle(false)
	_recompute_lifecycle_state()


func _clear_transient_inputs_and_hitstop(reset_camera: bool) -> void:
	release_all_actions()
	if reset_camera:
		var gf = GameFeel.get_existing(self)
		if gf != null and gf.has_method("on_lifecycle_interrupted"):
			gf.call("on_lifecycle_interrupted")


func _apply_background_fps_throttle(enabled: bool) -> void:
	if _background_fps_throttled == enabled:
		return
	_background_fps_throttled = enabled
	if has_node("/root/SettingsManager"):
		var sm: Node = get_node("/root/SettingsManager")
		if enabled:
			if sm.has_method("set_runtime_fps_override"):
				sm.call("set_runtime_fps_override", 10)
		else:
			if sm.has_method("clear_runtime_fps_override"):
				sm.call("clear_runtime_fps_override")


func _trigger_auto_pause_on_current_scene(reason: StringName) -> void:
	var tree: SceneTree = get_tree()
	if tree == null or tree.current_scene == null or not is_instance_valid(tree.current_scene):
		return
	_trigger_auto_pause_for_scene(tree.current_scene, reason)


func _trigger_auto_pause_for_scene(scene_node: Node, reason: StringName) -> void:
	if scene_node == null or not is_instance_valid(scene_node) or _is_shutting_down:
		return
	var hud: Node = scene_node.get_node_or_null("CombatHUD")
	if hud != null and hud.has_method("request_lifecycle_pause"):
		var opened: bool = bool(hud.call("request_lifecycle_pause", reason))
		if opened:
			_lifecycle_paused = true
			auto_pause_requested.emit(reason)


func _recompute_lifecycle_state() -> void:
	var next_state: int = AppLifecycleState.FOREGROUND_ACTIVE
	var tree: SceneTree = get_tree()
	var tree_paused: bool = tree != null and tree.paused
	if _is_shutting_down:
		next_state = AppLifecycleState.SHUTTING_DOWN
	elif _app_suspended:
		next_state = AppLifecycleState.BACKGROUND_SUSPENDED
	elif _is_transitioning:
		next_state = AppLifecycleState.TRANSITIONING
	elif tree_paused or _user_paused or _lifecycle_paused or not _app_has_focus:
		next_state = AppLifecycleState.FOREGROUND_PAUSED

	if next_state != _lifecycle_state:
		var prev: int = _lifecycle_state
		_lifecycle_state = next_state
		lifecycle_state_changed.emit(next_state, prev)


func _on_viewport_size_changed() -> void:
	refresh_safe_area(false)


func set_safe_area_override(safe_rect_px: Rect2i, ref_screen_size_px: Vector2i) -> void:
	_has_safe_area_override = true
	_override_safe_rect = safe_rect_px
	_override_screen_size = ref_screen_size_px
	refresh_safe_area(true)


func clear_safe_area_override() -> void:
	if not _has_safe_area_override:
		return
	_has_safe_area_override = false
	_override_safe_rect = Rect2i()
	_override_screen_size = Vector2i.ZERO
	refresh_safe_area(true)


func has_safe_area_override() -> bool:
	return _has_safe_area_override


func refresh_safe_area(force_emit: bool = false) -> Dictionary:
	var vp: Viewport = get_viewport()
	var vis_size: Vector2 = vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	if vis_size.x <= 0.0 or vis_size.y <= 0.0:
		vis_size = Vector2(1280.0, 720.0)

	var safe_rect: Rect2i
	var ref_size: Vector2
	if _has_safe_area_override:
		safe_rect = _override_safe_rect
		ref_size = Vector2(_override_screen_size)
	else:
		var screen_sz := Vector2(DisplayServer.screen_get_size())
		var raw_safe := Rect2i(DisplayServer.get_display_safe_area())
		var win_sz := Vector2(DisplayServer.window_get_size())
		if DisplayServer.get_name() == "headless" or screen_sz.x <= 0.0 or screen_sz.y <= 0.0 or raw_safe.size.x <= 0 or raw_safe.size.y <= 0:
			safe_rect = Rect2i()
			ref_size = Vector2.ZERO
		elif OS.has_feature("mobile") or (OS.get_name() in ["Android", "iOS"]):
			ref_size = win_sz if (win_sz.x > 0.0 and win_sz.y > 0.0) else screen_sz
			safe_rect = raw_safe
		else:
			# Desktop windowed/fullscreen: intersect window rect against display safe area
			var win_pos := DisplayServer.window_get_position()
			var win_i := Rect2i(win_pos, Vector2i(int(win_sz.x), int(win_sz.y)))
			if win_i.size.x > 0 and win_i.size.y > 0 and raw_safe.intersects(win_i):
				var clipped: Rect2i = raw_safe.intersection(win_i)
				safe_rect = Rect2i(clipped.position - win_i.position, clipped.size)
				ref_size = win_sz
			else:
				safe_rect = Rect2i()
				ref_size = Vector2.ZERO

	var raw_key: String = "%dx%d|%s|%s" % [int(vis_size.x), int(vis_size.y), str(safe_rect), str(ref_size)]
	if raw_key == _cached_safe_key and not force_emit:
		return _cached_raw_margins

	var l: int = 0
	var t: int = 0
	var r: int = 0
	var b: int = 0
	if ref_size.x > 0.0 and ref_size.y > 0.0 and safe_rect.size.x > 0 and safe_rect.size.y > 0:
		var sx: float = vis_size.x / ref_size.x
		var sy: float = vis_size.y / ref_size.y
		l = maxi(0, int(ceil(maxf(0.0, float(safe_rect.position.x)) * sx)))
		t = maxi(0, int(ceil(maxf(0.0, float(safe_rect.position.y)) * sy)))
		r = maxi(0, int(ceil(maxf(0.0, ref_size.x - float(safe_rect.end.x)) * sx)))
		b = maxi(0, int(ceil(maxf(0.0, ref_size.y - float(safe_rect.end.y)) * sy)))

	_cached_safe_key = raw_key
	var changed: bool = (
		int(_cached_raw_margins["left"]) != l
		or int(_cached_raw_margins["top"]) != t
		or int(_cached_raw_margins["right"]) != r
		or int(_cached_raw_margins["bottom"]) != b
	)
	_cached_raw_margins = {"left": l, "top": t, "right": r, "bottom": b}
	if changed or force_emit:
		safe_area_changed.emit(_cached_raw_margins.duplicate())
	return _cached_raw_margins


func get_safe_margins(base_left: int = 0, base_top: int = 0, base_right: int = 0, base_bottom: int = 0, inset_pad: int = 8) -> Dictionary:
	var raw: Dictionary = refresh_safe_area(false)
	var rl: int = int(raw.get("left", 0))
	var rt: int = int(raw.get("top", 0))
	var rr: int = int(raw.get("right", 0))
	var rb: int = int(raw.get("bottom", 0))
	return {
		"left": maxi(base_left, rl + inset_pad) if rl > 0 else base_left,
		"top": maxi(base_top, rt + inset_pad) if rt > 0 else base_top,
		"right": maxi(base_right, rr + inset_pad) if rr > 0 else base_right,
		"bottom": maxi(base_bottom, rb + inset_pad) if rb > 0 else base_bottom,
		"raw_left": rl,
		"raw_top": rt,
		"raw_right": rr,
		"raw_bottom": rb,
	}


func get_safe_viewport_rect(base_left: int = 0, base_top: int = 0, base_right: int = 0, base_bottom: int = 0, inset_pad: int = 8) -> Rect2:
	var vp: Viewport = get_viewport()
	var vis: Vector2 = vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	var m: Dictionary = get_safe_margins(base_left, base_top, base_right, base_bottom, inset_pad)
	var x0: float = float(m["left"])
	var y0: float = float(m["top"])
	var w: float = maxf(64.0, vis.x - x0 - float(m["right"]))
	var h: float = maxf(64.0, vis.y - y0 - float(m["bottom"]))
	return Rect2(x0, y0, w, h)


func apply_safe_margin_container(mc: MarginContainer, base_left: int, base_top: int, base_right: int, base_bottom: int, inset_pad: int = 8) -> Dictionary:
	var m: Dictionary = get_safe_margins(base_left, base_top, base_right, base_bottom, inset_pad)
	if mc != null:
		mc.add_theme_constant_override("margin_left", int(m["left"]))
		mc.add_theme_constant_override("margin_top", int(m["top"]))
		mc.add_theme_constant_override("margin_right", int(m["right"]))
		mc.add_theme_constant_override("margin_bottom", int(m["bottom"]))
	return m


func apply_safe_control_offsets(ctrl: Control, base_left: int = 0, base_top: int = 0, base_right: int = 0, base_bottom: int = 0, inset_pad: int = 8) -> Dictionary:
	var m: Dictionary = get_safe_margins(base_left, base_top, base_right, base_bottom, inset_pad)
	if ctrl != null:
		ctrl.offset_left = float(m["left"])
		ctrl.offset_top = float(m["top"])
		ctrl.offset_right = -float(m["right"])
		ctrl.offset_bottom = -float(m["bottom"])
	return m


func set_move_axis(axis_x: float) -> void:
	_virtual_move_axis = clampf(axis_x, -1.0, 1.0)
	_is_joystick_active = not is_zero_approx(_virtual_move_axis)

	var left_pressed: bool = _virtual_move_axis < -0.2
	var right_pressed: bool = _virtual_move_axis > 0.2
	set_action_pressed(&"move_left", left_pressed)
	set_action_pressed(&"move_right", right_pressed)


func get_horizontal_intensity() -> float:
	if _is_joystick_active:
		return absf(_virtual_move_axis)
	return 1.0


func set_manual_aim_direction(dir: Vector2) -> void:
	if dir.is_zero_approx():
		clear_manual_aim()
		return
	_manual_aim_dir = dir.normalized()
	_manual_aim_active = true


func clear_manual_aim() -> void:
	_manual_aim_active = false
	_manual_aim_dir = Vector2.RIGHT


func has_manual_aim() -> bool:
	return _manual_aim_active


func get_manual_aim_direction() -> Vector2:
	return _manual_aim_dir


func is_action_pressed(action: StringName) -> bool:
	return bool(_pressed_actions.get(action, false))


var _releasing_actions: bool = false


func set_action_pressed(action: StringName, pressed: bool) -> void:
	if pressed and (_app_suspended or _is_shutting_down or _is_transitioning):
		return
	var currently_pressed: bool = bool(_pressed_actions.get(action, false))
	if currently_pressed == pressed:
		return

	_pressed_actions[action] = pressed
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


func release_all_actions() -> void:
	if _releasing_actions:
		return
	_releasing_actions = true
	_input_epoch += 1
	_virtual_move_axis = 0.0
	_is_joystick_active = false
	clear_manual_aim()
	for action in _pressed_actions.keys():
		if bool(_pressed_actions[action]):
			Input.action_release(action)
		_pressed_actions[action] = false
	for act in GAMEPLAY_RELEASE_ACTIONS:
		if Input.is_action_pressed(act):
			Input.action_release(act)
	touch_controls_reset_requested.emit()
	_releasing_actions = false
