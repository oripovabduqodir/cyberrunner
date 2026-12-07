extends Control
class_name LevelSelect

## Darajalarni tanlash oynasi: LevelProgressManager asosida qulfni ochadi.

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
const NEON_CITY_SCENE: String = "res://scenes/levels/neon_city.tscn"
const SECRET_LAB_SCENE: String = "res://scenes/levels/secret_laboratory.tscn"
const FINAL_BATTLE_SCENE: String = "res://scenes/levels/final_battle.tscn"

@onready var safe_area: MarginContainer = $SafeArea
@onready var cards_row: HBoxContainer = $SafeArea/VBox/CardsRow
@onready var play_level_1_button: CyberButton = $SafeArea/VBox/CardsRow/Card1/Margin/VBox/PlayLevel1Button
@onready var sector_1_label: Label = $SafeArea/VBox/CardsRow/Card1/Margin/VBox/Banner/SectorCode
@onready var play_level_2_button: CyberButton = $SafeArea/VBox/CardsRow/Card2/Margin/VBox/LockedButton2
@onready var sector_2_label: Label = $SafeArea/VBox/CardsRow/Card2/Margin/VBox/Banner/SectorCode
@onready var desc_2_label: Label = $SafeArea/VBox/CardsRow/Card2/Margin/VBox/Desc
@onready var play_level_3_button: CyberButton = $SafeArea/VBox/CardsRow/Card3/Margin/VBox/LockedButton3
@onready var sector_3_label: Label = $SafeArea/VBox/CardsRow/Card3/Margin/VBox/Banner/SectorCode
@onready var desc_3_label: Label = $SafeArea/VBox/CardsRow/Card3/Margin/VBox/Desc
@onready var back_button: CyberButton = $SafeArea/VBox/FooterRow/BackButton


func _ready() -> void:
	play_level_1_button.pressed.connect(func() -> void:
		LevelProgressManager.start_new_run()
		SceneTransition.change_scene_to_file(NEON_CITY_SCENE)
	)
	play_level_2_button.pressed.connect(func() -> void:
		SceneTransition.change_scene_to_file(SECRET_LAB_SCENE)
	)
	play_level_3_button.pressed.connect(func() -> void:
		SceneTransition.change_scene_to_file(FINAL_BATTLE_SCENE)
	)
	back_button.pressed.connect(_on_back_pressed)

	_refresh_unlock_state()
	if has_node("/root/AudioManager"):
		AudioManager.play_music(AudioManager.MusicState.MAIN_MENU)
	MobileInputManager.safe_area_changed.connect(_on_safe_area_changed)
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()
	play_level_1_button.grab_focus()


func _on_safe_area_changed(_margins: Dictionary) -> void:
	_update_responsive_layout()


func _update_responsive_layout() -> void:
	var m: Dictionary = MobileInputManager.apply_safe_margin_container(safe_area, 48, 36, 48, 32, 8)
	var vp_size: Vector2 = get_viewport_rect().size
	var safe_w: float = (vp_size.x if vp_size.x > 0.0 else 1280.0) - float(m["left"]) - float(m["right"])
	cards_row.add_theme_constant_override("separation", 14 if safe_w < 1100.0 else 22)


func _refresh_unlock_state() -> void:
	var l2_unlocked: bool = LevelProgressManager.is_level_unlocked(2)
	sector_1_label.text = "SEKTOR // 01  [TUGALLANGAN]" if l2_unlocked else "SEKTOR // 01  [OCHIQ]"

	play_level_2_button.disabled = not l2_unlocked
	play_level_2_button.text = "BOSHLASH" if l2_unlocked else "QULFLANGAN"
	var l3_unlocked: bool = LevelProgressManager.is_level_unlocked(3)
	if l3_unlocked:
		sector_2_label.text = "SEKTOR // 02  [TUGALLANGAN]"
	elif l2_unlocked:
		sector_2_label.text = "SEKTOR // 02  [OCHIQ]"
	else:
		sector_2_label.text = "SEKTOR // 02  [QULFLANGAN]"
	if l2_unlocked:
		desc_2_label.text = "Yashirin yerosti robotlar laboratoriyasi. Tuzoqlar va Kalit Karta tizimi."

	play_level_3_button.disabled = not l3_unlocked
	play_level_3_button.text = "BOSHLASH" if l3_unlocked else "QULFLANGAN"
	if LevelProgressManager.is_game_completed():
		sector_3_label.text = "SEKTOR // 03  [TUGALLANGAN]"
	else:
		sector_3_label.text = "SEKTOR // 03  [OCHIQ]" if l3_unlocked else "SEKTOR // 03  [QULFLANGAN]"
	if l3_unlocked:
		desc_3_label.text = "Markaziy boshqaruv tizimi yadrosi. OMEGA-X yakuniy jangi."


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
