extends Control
class_name SettingsMenu

## O'yin sozlamalari oynasi: Audio (Master, Music, SFX, UI, Ambience, Mute All), Fullscreen (PC), FPS Limit, Visual Effects va Mobil boshqaruv.

signal closed

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"

@export var embedded_mode: bool = false

@onready var cyber_background: CyberBackground = $CyberBackground
@onready var center_container: CenterContainer = $Center
@onready var main_panel: PanelContainer = $Center/MainPanel
@onready var master_slider: HSlider = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/MasterSliderRow/MasterSlider
@onready var master_value_label: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/MasterSliderRow/MasterValue
@onready var music_slider: HSlider = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/MusicSliderRow/MusicSlider
@onready var music_value_label: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/MusicSliderRow/MusicValue
@onready var sfx_slider: HSlider = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/SfxSliderRow/SfxSlider
@onready var sfx_value_label: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/SfxSliderRow/SfxValue
@onready var ui_slider: HSlider = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/UiSliderRow/UiSlider
@onready var ui_value_label: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/UiSliderRow/UiValue
@onready var ambience_slider: HSlider = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/AmbienceSliderRow/AmbienceSlider
@onready var ambience_value_label: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/AmbienceSliderRow/AmbienceValue
@onready var mute_all_check: CheckBox = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/MuteAllCheck
@onready var fullscreen_label: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/FullscreenLabel
@onready var fullscreen_check: CheckBox = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/FullscreenCheck
@onready var profile_option: OptionButton = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/ProfileOption
@onready var fps_option: OptionButton = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/FpsOption
@onready var vfx_option: OptionButton = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/VisualEffectsOption
@onready var camera_shake_check: CheckBox = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/CameraShakeCheck
@onready var reduced_flash_check: CheckBox = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/ReducedFlashCheck
@onready var preview_label: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/PreviewLabel
@onready var preview_check: CheckBox = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/PreviewCheck
@onready var auto_aim_check: CheckBox = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/AutoAimCheck
@onready var touch_opacity_slider: HSlider = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/OpacityRow/OpacitySlider
@onready var touch_opacity_value: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/OpacityRow/OpacityValue
@onready var touch_size_slider: HSlider = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/SizeRow/SizeSlider
@onready var touch_size_value: Label = $Center/MainPanel/Margin/VBox/Scroll/FormGrid/SizeRow/SizeValue

@onready var status_label: Label = $Center/MainPanel/Margin/VBox/StatusLabel
@onready var apply_button: CyberButton = $Center/MainPanel/Margin/VBox/ButtonsRow/ApplyButton
@onready var reset_button: CyberButton = $Center/MainPanel/Margin/VBox/ButtonsRow/ResetButton
@onready var back_button: CyberButton = $Center/MainPanel/Margin/VBox/ButtonsRow/BackButton

var _has_unsaved_changes: bool = false
var _is_syncing_ui: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if embedded_mode:
		cyber_background.visible = false
	elif has_node("/root/AudioManager"):
		AudioManager.play_music(AudioManager.MusicState.MAIN_MENU)

	_setup_options()
	_setup_platform_visibility()
	_load_from_manager()

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	ui_slider.value_changed.connect(_on_ui_changed)
	ambience_slider.value_changed.connect(_on_ambience_changed)
	mute_all_check.toggled.connect(_on_mute_all_toggled)
	fullscreen_check.toggled.connect(func(_p: bool) -> void: _mark_dirty())
	profile_option.item_selected.connect(_on_profile_selected)
	fps_option.item_selected.connect(_on_fps_selected)
	vfx_option.item_selected.connect(_on_vfx_selected)
	camera_shake_check.toggled.connect(func(_p: bool) -> void: _mark_dirty())
	reduced_flash_check.toggled.connect(func(_p: bool) -> void: _mark_dirty())
	preview_check.toggled.connect(func(_p: bool) -> void: _mark_dirty())
	auto_aim_check.toggled.connect(func(_p: bool) -> void: _mark_dirty())
	touch_opacity_slider.value_changed.connect(_on_touch_opacity_changed)
	touch_size_slider.value_changed.connect(_on_touch_size_changed)

	apply_button.pressed.connect(_on_apply_pressed)
	reset_button.pressed.connect(_on_reset_defaults_pressed)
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
	main_panel.custom_minimum_size = Vector2(minf(760.0, safe_w - 16.0), minf(560.0, safe_h - 16.0))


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


func _setup_options() -> void:
	profile_option.clear()
	profile_option.add_item("PAST — Quvvat tejash", SettingsManager.PerformanceProfile.LOW)
	profile_option.add_item("O‘RTA — Muvozanatli", SettingsManager.PerformanceProfile.MEDIUM)
	profile_option.add_item("YUQORI — Yuqori sifat", SettingsManager.PerformanceProfile.HIGH)
	profile_option.add_item("MAXSUS", SettingsManager.PerformanceProfile.CUSTOM)

	vfx_option.clear()
	vfx_option.add_item("Past", SettingsManager.VisualQuality.LOW)
	vfx_option.add_item("O‘rta", SettingsManager.VisualQuality.MEDIUM)
	vfx_option.add_item("Yuqori", SettingsManager.VisualQuality.HIGH)

	fps_option.clear()
	fps_option.add_item("30 FPS", 30)
	fps_option.add_item("60 FPS", 60)
	fps_option.add_item("Cheksiz", 0)


func _setup_platform_visibility() -> void:
	var is_pc: bool = SettingsManager.is_desktop_platform()
	fullscreen_label.visible = is_pc
	fullscreen_check.visible = is_pc
	preview_label.visible = is_pc
	preview_check.visible = is_pc


func _load_from_manager() -> void:
	_is_syncing_ui = true
	master_slider.set_value_no_signal(roundf(SettingsManager.master_volume * 100.0))
	music_slider.set_value_no_signal(roundf(SettingsManager.music_volume * 100.0))
	sfx_slider.set_value_no_signal(roundf(SettingsManager.sfx_volume * 100.0))
	ui_slider.set_value_no_signal(roundf(SettingsManager.ui_volume * 100.0))
	ambience_slider.set_value_no_signal(roundf(SettingsManager.ambience_volume * 100.0))
	mute_all_check.set_pressed_no_signal(SettingsManager.mute_all)
	fullscreen_check.set_pressed_no_signal(SettingsManager.fullscreen)
	var prof_idx: int = profile_option.get_item_index(SettingsManager.performance_profile)
	profile_option.select(prof_idx if prof_idx != -1 else 2)
	vfx_option.select(SettingsManager.visual_effects)

	var fps_idx: int = fps_option.get_item_index(SettingsManager.fps_limit)
	fps_option.select(fps_idx if fps_idx != -1 else 1)

	camera_shake_check.set_pressed_no_signal(SettingsManager.camera_shake_enabled)
	reduced_flash_check.set_pressed_no_signal(SettingsManager.reduced_flash)
	preview_check.set_pressed_no_signal(SettingsManager.mobile_controls_preview)
	auto_aim_check.set_pressed_no_signal(SettingsManager.auto_aim)
	touch_opacity_slider.set_value_no_signal(roundf(SettingsManager.touch_opacity * 100.0))
	touch_size_slider.set_value_no_signal(roundf(SettingsManager.touch_scale * 100.0))

	_update_labels()
	status_label.text = ""
	_has_unsaved_changes = false
	_is_syncing_ui = false


func _update_labels() -> void:
	master_value_label.text = "%d%%" % int(master_slider.value)
	music_value_label.text = "%d%%" % int(music_slider.value)
	sfx_value_label.text = "%d%%" % int(sfx_slider.value)
	ui_value_label.text = "%d%%" % int(ui_slider.value)
	ambience_value_label.text = "%d%%" % int(ambience_slider.value)
	touch_opacity_value.text = "%d%%" % int(touch_opacity_slider.value)
	touch_size_value.text = "%d%%" % int(touch_size_slider.value)


func _on_master_changed(val: float) -> void:
	_update_labels()
	SettingsManager.set_bus_volume_linear(&"Master", val / 100.0)
	_mark_dirty()


func _on_music_changed(val: float) -> void:
	_update_labels()
	SettingsManager.set_bus_volume_linear(&"Music", val / 100.0)
	_mark_dirty()


func _on_sfx_changed(val: float) -> void:
	_update_labels()
	SettingsManager.set_bus_volume_linear(&"SFX", val / 100.0)
	_mark_dirty()


func _on_ui_changed(val: float) -> void:
	_update_labels()
	SettingsManager.set_bus_volume_linear(&"UI", val / 100.0)
	_mark_dirty()


func _on_ambience_changed(val: float) -> void:
	_update_labels()
	SettingsManager.set_bus_volume_linear(&"Ambience", val / 100.0)
	_mark_dirty()


func _on_mute_all_toggled(pressed: bool) -> void:
	var preview_mute: bool = pressed or (master_slider.value / 100.0) <= 0.001
	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx != -1:
		if has_node("/root/AudioManager"):
			AudioManager.set_bus_mute(&"Master", preview_mute)
		else:
			AudioServer.set_bus_mute(master_idx, preview_mute)
	_mark_dirty()


func _on_profile_selected(index: int) -> void:
	if _is_syncing_ui:
		return
	var prof_id: int = profile_option.get_item_id(index)
	if prof_id == SettingsManager.PerformanceProfile.CUSTOM:
		_mark_dirty()
		return
	var preset: Dictionary = SettingsManager.get_profile_preset(prof_id)
	var target_fps: int = int(preset["fps_limit"])
	var target_vfx: int = int(preset["visual_effects"])
	var prev_fps: int = fps_option.get_selected_id()
	var prev_vfx: int = vfx_option.get_selected_id()
	if prev_fps == target_fps and prev_vfx == target_vfx and SettingsManager.performance_profile == prof_id:
		return
	_is_syncing_ui = true
	var fps_idx: int = fps_option.get_item_index(target_fps)
	if fps_idx != -1:
		fps_option.select(fps_idx)
	var vfx_idx: int = vfx_option.get_item_index(target_vfx)
	if vfx_idx != -1:
		vfx_option.select(vfx_idx)
	_is_syncing_ui = false
	if prev_vfx != target_vfx:
		SettingsManager.visual_effects_changed.emit(target_vfx)
	_mark_dirty()


func _on_fps_selected(_index: int) -> void:
	if _is_syncing_ui:
		return
	_select_custom_profile_ui()
	_mark_dirty()


func _on_vfx_selected(index: int) -> void:
	if _is_syncing_ui:
		return
	_select_custom_profile_ui()
	SettingsManager.visual_effects_changed.emit(vfx_option.get_item_id(index))
	_mark_dirty()


func _select_custom_profile_ui() -> void:
	_is_syncing_ui = true
	var custom_idx: int = profile_option.get_item_index(SettingsManager.PerformanceProfile.CUSTOM)
	if custom_idx != -1:
		profile_option.select(custom_idx)
	_is_syncing_ui = false


func _on_touch_opacity_changed(_val: float) -> void:
	_update_labels()
	_mark_dirty()


func _on_touch_size_changed(_val: float) -> void:
	_update_labels()
	_mark_dirty()


func _mark_dirty() -> void:
	if _is_syncing_ui:
		return
	_has_unsaved_changes = true
	status_label.text = ""


func _on_apply_pressed() -> void:
	SettingsManager.master_volume = master_slider.value / 100.0
	SettingsManager.music_volume = music_slider.value / 100.0
	SettingsManager.sfx_volume = sfx_slider.value / 100.0
	SettingsManager.ui_volume = ui_slider.value / 100.0
	SettingsManager.ambience_volume = ambience_slider.value / 100.0
	SettingsManager.mute_all = mute_all_check.button_pressed
	SettingsManager.fullscreen = fullscreen_check.button_pressed
	SettingsManager.performance_profile = profile_option.get_selected_id()
	SettingsManager.fps_limit = fps_option.get_selected_id()
	SettingsManager.visual_effects = vfx_option.get_selected_id()
	SettingsManager.camera_shake_enabled = camera_shake_check.button_pressed
	SettingsManager.reduced_flash = reduced_flash_check.button_pressed
	SettingsManager.mobile_controls_preview = preview_check.button_pressed
	SettingsManager.auto_aim = auto_aim_check.button_pressed
	SettingsManager.touch_opacity = touch_opacity_slider.value / 100.0
	SettingsManager.touch_scale = touch_size_slider.value / 100.0

	SettingsManager.apply_all_settings()
	SettingsManager.save_settings()
	_has_unsaved_changes = false
	if has_node("/root/AudioManager"):
		AudioManager.play_ui(&"ui_confirm")
	status_label.text = "SOZLAMALAR SAQLANDI"


func _on_reset_defaults_pressed() -> void:
	_is_syncing_ui = true
	master_slider.set_value_no_signal(85.0)
	music_slider.set_value_no_signal(75.0)
	sfx_slider.set_value_no_signal(85.0)
	ui_slider.set_value_no_signal(85.0)
	ambience_slider.set_value_no_signal(75.0)
	mute_all_check.set_pressed_no_signal(false)
	fullscreen_check.set_pressed_no_signal(false)
	var prof_idx: int = profile_option.get_item_index(SettingsManager.PerformanceProfile.HIGH)
	profile_option.select(prof_idx if prof_idx != -1 else 2)
	var fps_idx: int = fps_option.get_item_index(60)
	fps_option.select(fps_idx if fps_idx != -1 else 1)
	vfx_option.select(SettingsManager.VisualQuality.HIGH)
	camera_shake_check.set_pressed_no_signal(true)
	reduced_flash_check.set_pressed_no_signal(false)
	preview_check.set_pressed_no_signal(false)
	auto_aim_check.set_pressed_no_signal(true)
	touch_opacity_slider.set_value_no_signal(80.0)
	touch_size_slider.set_value_no_signal(115.0)
	_update_labels()
	_is_syncing_ui = false
	_on_apply_pressed()
	status_label.text = "STANDART QIYMATLAR TIKLANDI"


func _on_back_pressed() -> void:
	if _has_unsaved_changes:
		SettingsManager.load_settings()
		SettingsManager.apply_all_settings()

	if has_node("/root/AudioManager"):
		AudioManager.play_ui(&"ui_back")

	if embedded_mode:
		closed.emit()
	else:
		SceneTransition.change_scene_to_file(MAIN_MENU_SCENE)
