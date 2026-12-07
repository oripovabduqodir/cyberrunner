extends Control
class_name PauseMenu

## O'yin ichidagi Pauza menyusi (process_mode = ALWAYS).
## RESUME, SETTINGS, RESTART LEVEL va MAIN MENU ni boshqaradi.

signal pause_opened
signal resumed
signal restart_requested
signal main_menu_requested

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")
const SETTINGS_SCENE: PackedScene = preload("res://scenes/ui/settings_menu.tscn")

@onready var center_container: CenterContainer = $Center
@onready var main_panel: PanelContainer = $Center/MainPanel
@onready var resume_btn: CyberButton = $Center/MainPanel/Margin/VBox/ResumeButton
@onready var settings_btn: CyberButton = $Center/MainPanel/Margin/VBox/SettingsButton
@onready var restart_btn: CyberButton = $Center/MainPanel/Margin/VBox/RestartButton
@onready var menu_btn: CyberButton = $Center/MainPanel/Margin/VBox/MainMenuButton

var _settings_instance: SettingsMenu = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	resume_btn.pressed.connect(close_pause)
	settings_btn.pressed.connect(_on_settings_pressed)
	restart_btn.pressed.connect(_on_restart_pressed)
	menu_btn.pressed.connect(_on_main_menu_pressed)
	MobileInputManager.safe_area_changed.connect(_on_safe_area_changed)
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()


func _on_safe_area_changed(_margins: Dictionary) -> void:
	_update_responsive_layout()


func _update_responsive_layout() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = Vector2(1280.0, 720.0)
	var m: Dictionary = MobileInputManager.apply_safe_control_offsets(center_container, 16, 16, 16, 16, 8)
	var safe_w: float = maxf(320.0, vp_size.x - float(m["left"]) - float(m["right"]))
	var safe_h: float = maxf(240.0, vp_size.y - float(m["top"]) - float(m["bottom"]))
	main_panel.custom_minimum_size = Vector2(minf(400.0, safe_w - 16.0), minf(340.0, safe_h - 16.0))


func _exit_tree() -> void:
	if get_tree().paused:
		get_tree().paused = false


func open_pause(from_lifecycle: bool = false) -> void:
	if visible:
		return
	visible = true
	main_panel.visible = true
	get_tree().paused = true
	var gf = GameFeel.get_existing(self)
	if gf != null and gf.has_method("on_lifecycle_interrupted"):
		gf.call("on_lifecycle_interrupted")
	MobileInputManager.release_all_actions()
	if from_lifecycle:
		MobileInputManager.notify_lifecycle_pause_opened()
	else:
		MobileInputManager.notify_user_pause_opened()
	if has_node("/root/AudioManager"):
		AudioManager.on_pause_opened()
		if not from_lifecycle:
			AudioManager.play_ui(&"ui_pause")
	pause_opened.emit()
	resume_btn.grab_focus()


func close_pause() -> void:
	if not visible and not get_tree().paused:
		return
	if has_node("/root/MobileInputManager") and not MobileInputManager.can_resume_gameplay():
		return
	if _settings_instance != null and is_instance_valid(_settings_instance):
		_settings_instance.queue_free()
		_settings_instance = null
	visible = false
	get_tree().paused = false
	MobileInputManager.notify_pause_closed()
	if has_node("/root/AudioManager"):
		AudioManager.on_pause_closed()
		AudioManager.play_ui(&"ui_resume")
	resumed.emit()


func handle_android_back() -> void:
	if _settings_instance != null and is_instance_valid(_settings_instance):
		if _settings_instance.has_method("_on_back_pressed"):
			_settings_instance.call("_on_back_pressed")
		else:
			_on_settings_closed()
		return
	close_pause()


func is_embedded_settings_open() -> bool:
	return _settings_instance != null and is_instance_valid(_settings_instance)


func _on_settings_pressed() -> void:
	if _settings_instance != null and is_instance_valid(_settings_instance):
		return
	main_panel.visible = false
	_settings_instance = SETTINGS_SCENE.instantiate() as SettingsMenu
	_settings_instance.embedded_mode = true
	_settings_instance.closed.connect(_on_settings_closed)
	add_child(_settings_instance)


func _on_settings_closed() -> void:
	if _settings_instance != null and is_instance_valid(_settings_instance):
		_settings_instance.queue_free()
		_settings_instance = null
	main_panel.visible = true
	settings_btn.grab_focus()


func _on_restart_pressed() -> void:
	get_tree().paused = false
	visible = false
	MobileInputManager.notify_pause_closed()
	if has_node("/root/AudioManager"):
		AudioManager.on_pause_closed()
		AudioManager.on_restart_level()
	restart_requested.emit()


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	visible = false
	MobileInputManager.notify_pause_closed()
	if has_node("/root/AudioManager"):
		AudioManager.on_pause_closed()
		AudioManager.clear_transient_sfx()
	main_menu_requested.emit()
