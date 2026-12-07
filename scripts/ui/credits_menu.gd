extends Control
class_name CreditsMenu

## O'yin mualliflari va tasdiqlangan grafik litsenziyalari oynasi.

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"

@onready var center_container: CenterContainer = $Center
@onready var main_panel: PanelContainer = $Center/MainPanel
@onready var back_button: CyberButton = $Center/MainPanel/Margin/VBox/Footer/BackButton


func _ready() -> void:
	if has_node("/root/AudioManager"):
		AudioManager.play_music(AudioManager.MusicState.MAIN_MENU)
	back_button.pressed.connect(_on_back_pressed)
	MobileInputManager.safe_area_changed.connect(_on_safe_area_changed)
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()
	back_button.grab_focus()


func _on_safe_area_changed(_margins: Dictionary) -> void:
	_update_responsive_layout()


func _update_responsive_layout() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = Vector2(1280.0, 720.0)
	var m: Dictionary = MobileInputManager.apply_safe_control_offsets(center_container, 16, 16, 16, 16, 8)
	var safe_w: float = maxf(320.0, vp_size.x - float(m["left"]) - float(m["right"]))
	var safe_h: float = maxf(240.0, vp_size.y - float(m["top"]) - float(m["bottom"]))
	main_panel.custom_minimum_size = Vector2(minf(780.0, safe_w - 16.0), minf(520.0, safe_h - 16.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()


func _handle_android_back() -> void:
	_on_back_pressed()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if has_node("/root/MobileInputManager") and not MobileInputManager.consume_android_back_event():
			return
		_handle_android_back()


func _on_back_pressed() -> void:
	SceneTransition.change_scene_to_file(MAIN_MENU_SCENE)
