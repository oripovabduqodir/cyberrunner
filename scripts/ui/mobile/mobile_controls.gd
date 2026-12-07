extends Control
class_name MobileControls

## Mobil sensorli boshqaruv paneli (Safe Area, Responsive Anchors, Cooldown & Energy indikatorlari).

signal pause_requested

@onready var safe_margin: MarginContainer = $SafeMargin
@onready var left_area: Control = $SafeMargin/BottomRow/LeftArea
@onready var right_area: Control = $SafeMargin/BottomRow/RightArea
@onready var joystick: Control = $SafeMargin/BottomRow/LeftArea/VirtualJoystick
@onready var fire_btn: MobileActionButton = $SafeMargin/BottomRow/RightArea/FireButton
@onready var jump_btn: MobileActionButton = $SafeMargin/BottomRow/RightArea/JumpButton
@onready var dash_btn: MobileActionButton = $SafeMargin/BottomRow/RightArea/DashButton
@onready var slash_btn: MobileActionButton = $SafeMargin/BottomRow/RightArea/SlashButton
@onready var reload_btn: MobileActionButton = $SafeMargin/BottomRow/RightArea/ReloadButton
@onready var pause_btn: MobileActionButton = $SafeMargin/TopBar/PauseButton

var _player_ref: Player = null
var _effective_touch_scale: float = 1.0
var _last_layout_signature: String = ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_btn.button_tapped.connect(func() -> void: pause_requested.emit())

	SettingsManager.mobile_settings_changed.connect(_apply_settings)
	MobileInputManager.safe_area_changed.connect(_on_safe_area_changed)
	MobileInputManager.touch_controls_reset_requested.connect(release_all_touch_controls)
	get_viewport().size_changed.connect(_on_viewport_resized)

	_apply_settings()


func bind_player(player: Player) -> void:
	_player_ref = player


func get_effective_touch_scale() -> float:
	return _effective_touch_scale


func release_all_touch_controls() -> void:
	if joystick != null and joystick.has_method("force_release"):
		joystick.call("force_release")
	for btn in [fire_btn, jump_btn, dash_btn, slash_btn, reload_btn, pause_btn]:
		if btn != null and btn.has_method("force_release"):
			btn.call("force_release")
	MobileInputManager.release_all_actions()


func set_controls_visible(should_show: bool) -> void:
	visible = should_show
	if not should_show:
		release_all_touch_controls()
	else:
		_update_safe_area(true)
		if safe_margin != null:
			safe_margin.queue_sort()


func _process(_delta: float) -> void:
	var tree: SceneTree = get_tree()
	if not visible or (tree != null and tree.paused) or _player_ref == null or not is_instance_valid(_player_ref):
		return

	# Dash energiya va cooldown indikatori
	var can_dash_energy: bool = _player_ref.energy_component.can_spend(_player_ref.dash_energy_cost)
	dash_btn.set_resource_available(can_dash_energy)
	var dash_cd: Timer = _player_ref.dash_cooldown_timer
	dash_btn.set_cooldown_ratio(dash_cd.time_left / maxf(dash_cd.wait_time, 0.01) if not dash_cd.is_stopped() else 0.0)

	# CyberBlade cooldown
	var blade_cd: Timer = _player_ref.cyber_blade.cooldown_timer
	slash_btn.set_cooldown_ratio(blade_cd.time_left / maxf(blade_cd.wait_time, 0.01) if not blade_cd.is_stopped() else 0.0)

	# Reload indikatori
	var pistol: PlasmaPistol = _player_ref.plasma_pistol
	if pistol.is_reloading():
		var rel_t: Timer = pistol.reload_timer
		reload_btn.set_cooldown_ratio(rel_t.time_left / maxf(rel_t.wait_time, 0.01))
		fire_btn.set_resource_available(false)
	else:
		reload_btn.set_cooldown_ratio(0.0)
		fire_btn.set_resource_available(pistol.current_magazine > 0 or pistol.current_reserve > 0)


func _on_viewport_resized() -> void:
	release_all_touch_controls()
	_update_safe_area()


func _on_safe_area_changed(_margins: Dictionary) -> void:
	_update_safe_area()


func _apply_settings() -> void:
	modulate.a = SettingsManager.touch_opacity
	set_controls_visible(SettingsManager.is_mobile_controls_active())
	_update_safe_area(true)


func _update_safe_area(force: bool = false) -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return

	var margins: Dictionary = MobileInputManager.apply_safe_margin_container(safe_margin, 20, 16, 20, 16, 8)
	var ml: int = int(margins["left"])
	var mt: int = int(margins["top"])
	var mr: int = int(margins["right"])
	var mb: int = int(margins["bottom"])
	var req_scale: float = clampf(SettingsManager.touch_scale, 0.75, 1.35)
	var sig: String = "%dx%d|%d:%d:%d:%d|%.3f" % [int(vp_size.x), int(vp_size.y), ml, mt, mr, mb, req_scale]
	if sig == _last_layout_signature and not force:
		return
	_last_layout_signature = sig

	var safe_w: float = maxf(320.0, vp_size.x - float(ml + mr))
	var safe_h: float = maxf(240.0, vp_size.y - float(mt + mb))
	# Joystick (202 px from left margin) + RightArea (348 px from right margin) + gap >= 40 px
	var max_fit_w: float = (safe_w - 40.0) / 550.0
	# Top HUD/Boss height (146 px) + RightArea (276 px) + gap >= 16 px
	var max_fit_h: float = (safe_h - 162.0) / 276.0
	_effective_touch_scale = clampf(req_scale, 0.55, minf(req_scale, minf(max_fit_w, max_fit_h)))

	joystick.pivot_offset = Vector2(0.0, joystick.size.y)
	joystick.scale = Vector2(_effective_touch_scale, _effective_touch_scale)
	right_area.pivot_offset = right_area.size
	right_area.scale = Vector2(_effective_touch_scale, _effective_touch_scale)

	# PauseButton sits directly to the left of TopRightPanel (width <= 274 px) inside SafeMargin
	var right_hud_w: float = 274.0 if safe_w >= 860.0 else clampf(safe_w * 0.25, 220.0, 274.0)
	pause_btn.offset_left = -(right_hud_w + 90.0)
	pause_btn.offset_right = -(right_hud_w + 14.0)
	pause_btn.offset_top = 4.0
	pause_btn.offset_bottom = 76.0
