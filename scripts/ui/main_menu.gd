extends Control
class_name MainMenu

## CYBER RUNNER asosiy menyusi.
## Logotip glitch animatsiyasi, Fade In, navigatsiya va Exit tasdiqlash oynasini boshqaradi.

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")
const NEON_CITY_SCENE: String = "res://scenes/levels/neon_city.tscn"
const LEVEL_SELECT_SCENE: String = "res://scenes/ui/level_select.tscn"
const SETTINGS_SCENE: String = "res://scenes/ui/settings_menu.tscn"
const CREDITS_SCENE: String = "res://scenes/ui/credits_menu.tscn"

@onready var safe_area: MarginContainer = $SafeArea
@onready var content_root: VBoxContainer = $SafeArea/MainContainer
@onready var logo_wrapper: Control = $SafeArea/MainContainer/HeaderBox/LogoWrapper
@onready var logo_main: Label = $SafeArea/MainContainer/HeaderBox/LogoWrapper/LogoMain
@onready var logo_glitch: Label = $SafeArea/MainContainer/HeaderBox/LogoWrapper/LogoGlitch
@onready var spacer_top: Control = $SafeArea/MainContainer/SpacerTop
@onready var menu_buttons: VBoxContainer = $SafeArea/MainContainer/MenuButtons
@onready var hero_platform: Node2D = $HeroPlatform
@onready var hero_showcase: AnimatedSprite2D = $HeroShowcase
@onready var play_button: CyberButton = $SafeArea/MainContainer/MenuButtons/PlayButton
@onready var select_level_button: CyberButton = $SafeArea/MainContainer/MenuButtons/SelectLevelButton
@onready var settings_button: CyberButton = $SafeArea/MainContainer/MenuButtons/SettingsButton
@onready var credits_button: CyberButton = $SafeArea/MainContainer/MenuButtons/CreditsButton
@onready var exit_button: CyberButton = $SafeArea/MainContainer/MenuButtons/ExitButton
@onready var version_label: Label = $SafeArea/MainContainer/FooterRow/VersionLabel
@onready var exit_overlay: ColorRect = $ExitOverlay
@onready var exit_center: CenterContainer = $ExitOverlay/Center
@onready var confirm_panel: PanelContainer = $ExitOverlay/Center/ConfirmPanel
@onready var yes_button: CyberButton = $ExitOverlay/Center/ConfirmPanel/Margin/VBox/ButtonsRow/YesButton
@onready var cancel_button: CyberButton = $ExitOverlay/Center/ConfirmPanel/Margin/VBox/ButtonsRow/CancelButton
@onready var glitch_timer: Timer = $GlitchTimer

var _logo_glitch_base_pos: Vector2


func _ready() -> void:
	_logo_glitch_base_pos = logo_glitch.position
	var app_version: String = str(ProjectSettings.get_setting("application/config/version", "1.0.0"))
	if not app_version.is_empty():
		version_label.text = "v" + app_version
	exit_overlay.visible = false

	play_button.pressed.connect(_on_play_pressed)
	select_level_button.pressed.connect(_on_select_level_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	yes_button.pressed.connect(_on_exit_confirmed)
	cancel_button.pressed.connect(_on_exit_cancelled)
	glitch_timer.wait_time = 4.2
	glitch_timer.timeout.connect(_on_glitch_timer_timeout)

	content_root.modulate.a = 0.0
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(content_root, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	SceneTransition.fade_in(0.35)
	if has_node("/root/AudioManager"):
		AudioManager.play_music(AudioManager.MusicState.MAIN_MENU)
		AudioManager.play_ambience(&"menu_cyber_wind")
	MobileInputManager.safe_area_changed.connect(_on_safe_area_changed)
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()
	play_button.grab_focus()


func _on_safe_area_changed(_margins: Dictionary) -> void:
	_update_responsive_layout()


func _update_responsive_layout() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = Vector2(1280.0, 720.0)
	var m: Dictionary = MobileInputManager.apply_safe_margin_container(safe_area, 56, 34, 56, 26, 8)
	MobileInputManager.apply_safe_control_offsets(exit_center, 16, 16, 16, 16, 8)
	var ml: float = float(m["left"])
	var mr: float = float(m["right"])
	var safe_w: float = maxf(320.0, vp_size.x - ml - mr)
	var safe_h: float = maxf(240.0, vp_size.y - float(m["top"]) - float(m["bottom"]))

	logo_wrapper.custom_minimum_size.x = minf(720.0, safe_w)
	var compact_v: bool = safe_h < 610.0
	content_root.add_theme_constant_override("separation", 14 if compact_v else 24)
	menu_buttons.add_theme_constant_override("separation", 10 if compact_v else 14)
	spacer_top.custom_minimum_size.y = 0.0 if compact_v else 8.0
	confirm_panel.custom_minimum_size = Vector2(minf(460.0, safe_w - 20.0), minf(210.0, safe_h - 20.0))

	var hero_x: float = clampf(vp_size.x - mr - 246.0, ml + 470.0, vp_size.x - 150.0)
	var base_y: float = maxf(440.0, vp_size.y * 0.611)
	hero_showcase.position = Vector2(hero_x, base_y)
	hero_platform.position = Vector2(hero_x, base_y + 98.0)


func _unhandled_input(event: InputEvent) -> void:
	if exit_overlay.visible and event.is_action_pressed("ui_cancel"):
		_on_exit_cancelled()
		get_viewport().set_input_as_handled()


func _handle_android_back() -> void:
	if exit_overlay.visible:
		_on_exit_cancelled()
	else:
		_on_exit_pressed()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if has_node("/root/MobileInputManager") and not MobileInputManager.consume_android_back_event():
			return
		_handle_android_back()


func _on_play_pressed() -> void:
	LevelProgressManager.start_new_run()
	SceneTransition.change_scene_to_file(NEON_CITY_SCENE)


func _on_select_level_pressed() -> void:
	SceneTransition.change_scene_to_file(LEVEL_SELECT_SCENE)


func _on_settings_pressed() -> void:
	SceneTransition.change_scene_to_file(SETTINGS_SCENE)


func _on_credits_pressed() -> void:
	SceneTransition.change_scene_to_file(CREDITS_SCENE)


func _on_exit_pressed() -> void:
	exit_overlay.visible = true
	cancel_button.grab_focus()


func _on_exit_confirmed() -> void:
	GameFeel.reset_all(self)
	if has_node("/root/AudioManager"):
		AudioManager.shutdown_for_exit(true)
	get_tree().quit()


func _on_exit_cancelled() -> void:
	exit_overlay.visible = false
	exit_button.grab_focus()


func _on_glitch_timer_timeout() -> void:
	if SettingsManager.visual_effects == SettingsManager.VisualQuality.LOW:
		return

	var tween: Tween = create_tween()
	tween.tween_property(logo_glitch, "position", _logo_glitch_base_pos + Vector2(2.5, -1.0), 0.04)
	tween.parallel().tween_property(logo_main, "position:x", -1.0, 0.04)
	tween.tween_property(logo_glitch, "position", _logo_glitch_base_pos + Vector2(-2.0, 1.0), 0.04)
	tween.parallel().tween_property(logo_main, "position:x", 1.0, 0.04)
	tween.tween_property(logo_glitch, "position", _logo_glitch_base_pos, 0.05)
	tween.parallel().tween_property(logo_main, "position:x", 0.0, 0.05)
