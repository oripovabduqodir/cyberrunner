extends Node

## Global sozlamalar boshqaruvchisi (Autoload: SettingsManager).
## Audio buslar (Master, Music, SFX, UI, Ambience, Mute All), ekran rejimi, FPS limit, vizual effektlar va mobil boshqaruvni boshqaradi.

signal visual_effects_changed(quality: int)
signal mobile_settings_changed
signal performance_profile_changed(profile: int)

const SETTINGS_PATH: String = "user://settings.cfg"

enum VisualQuality {
	LOW = 0,
	MEDIUM = 1,
	HIGH = 2,
}

enum PerformanceProfile {
	LOW = 0,
	MEDIUM = 1,
	HIGH = 2,
	CUSTOM = 3,
}

var master_volume: float = 0.85
var music_volume: float = 0.75
var sfx_volume: float = 0.85
var ui_volume: float = 0.85
var ambience_volume: float = 0.75
var mute_all: bool = false
var fullscreen: bool = false
var performance_profile: int = PerformanceProfile.HIGH
var visual_effects: int = VisualQuality.HIGH
var camera_shake_enabled: bool = true
var reduced_flash: bool = false

# Mobil va unumdorlik sozlamalari
var mobile_controls_preview: bool = false
var auto_aim: bool = true
var touch_opacity: float = 0.8
var touch_scale: float = 1.15
var fps_limit: int = 60 # 30, 60, 0 (Unlimited)

var _runtime_fps_override: int = -1
var last_save_error: int = OK


func _ready() -> void:
	_ensure_audio_buses()
	if not is_desktop_platform():
		fps_limit = 60
	load_settings()
	apply_all_settings()


func is_desktop_platform() -> bool:
	return OS.get_name() in ["Windows", "Linux", "macOS"]


func is_mobile_controls_active() -> bool:
	return OS.has_feature("mobile") or (OS.get_name() in ["Android", "iOS"]) or mobile_controls_preview


func _ensure_audio_buses() -> void:
	for bus_name in [&"Music", &"SFX", &"UI", &"Ambience"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var bus_idx: int = AudioServer.bus_count
			AudioServer.add_bus(bus_idx)
			AudioServer.set_bus_name(bus_idx, bus_name)
			AudioServer.set_bus_send(bus_idx, &"Master")


func set_bus_volume_linear(bus_name: StringName, linear_value: float) -> void:
	if has_node("/root/AudioManager"):
		var am: Node = get_node("/root/AudioManager")
		if am.has_method("set_bus_volume"):
			am.call("set_bus_volume", bus_name, linear_value)
			return
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	var clamped: float = clampf(linear_value, 0.0, 1.0)
	var db: float = -80.0 if clamped <= 0.001 else linear_to_db(clamped)
	AudioServer.set_bus_volume_db(bus_idx, db)
	if bus_name == &"Master":
		AudioServer.set_bus_mute(bus_idx, mute_all or clamped <= 0.001)
	else:
		AudioServer.set_bus_mute(bus_idx, clamped <= 0.001)


func set_mute_all_enabled(muted: bool) -> void:
	mute_all = muted
	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx != -1:
		var effective_mute: bool = mute_all or master_volume <= 0.001
		if has_node("/root/AudioManager"):
			var am: Node = get_node("/root/AudioManager")
			if am.has_method("set_bus_mute"):
				am.call("set_bus_mute", &"Master", effective_mute)
				return
		AudioServer.set_bus_mute(master_idx, effective_mute)


func apply_audio_settings() -> void:
	_ensure_audio_buses()
	set_bus_volume_linear(&"Master", master_volume)
	set_bus_volume_linear(&"Music", music_volume)
	set_bus_volume_linear(&"SFX", sfx_volume)
	set_bus_volume_linear(&"UI", ui_volume)
	set_bus_volume_linear(&"Ambience", ambience_volume)
	set_mute_all_enabled(mute_all)


func apply_display_settings() -> void:
	Engine.max_fps = _runtime_fps_override if _runtime_fps_override > 0 else fps_limit
	if not is_desktop_platform():
		return
	var target_mode: DisplayServer.WindowMode = (
		DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	)
	if DisplayServer.window_get_mode() != target_mode:
		DisplayServer.window_set_mode(target_mode)


func set_runtime_fps_override(temp_fps: int) -> void:
	var clamped: int = maxi(1, temp_fps)
	if _runtime_fps_override == clamped:
		return
	_runtime_fps_override = clamped
	Engine.max_fps = _runtime_fps_override


func clear_runtime_fps_override() -> void:
	if _runtime_fps_override == -1:
		return
	_runtime_fps_override = -1
	Engine.max_fps = fps_limit


func resolve_profile_for_settings(fps_val: int, vfx_val: int) -> int:
	if fps_val == 30 and vfx_val == VisualQuality.LOW:
		return PerformanceProfile.LOW
	if fps_val == 60 and vfx_val == VisualQuality.MEDIUM:
		return PerformanceProfile.MEDIUM
	if fps_val == 60 and vfx_val == VisualQuality.HIGH:
		return PerformanceProfile.HIGH
	return PerformanceProfile.CUSTOM


func get_profile_preset(profile_id: int) -> Dictionary:
	match profile_id:
		PerformanceProfile.LOW:
			return {"fps_limit": 30, "visual_effects": VisualQuality.LOW}
		PerformanceProfile.MEDIUM:
			return {"fps_limit": 60, "visual_effects": VisualQuality.MEDIUM}
		PerformanceProfile.HIGH:
			return {"fps_limit": 60, "visual_effects": VisualQuality.HIGH}
		_:
			return {"fps_limit": fps_limit, "visual_effects": visual_effects}


func set_performance_profile(profile_id: int, persist: bool = false) -> bool:
	var clamped_prof: int = clampi(profile_id, PerformanceProfile.LOW, PerformanceProfile.CUSTOM)
	var preset: Dictionary = get_profile_preset(clamped_prof)
	var target_fps: int = int(preset["fps_limit"])
	var target_vfx: int = int(preset["visual_effects"])

	var changed_prof: bool = performance_profile != clamped_prof
	var changed_fps: bool = fps_limit != target_fps
	var changed_vfx: bool = visual_effects != target_vfx
	if not changed_prof and not changed_fps and not changed_vfx:
		if persist:
			save_settings()
		return false

	performance_profile = clamped_prof
	fps_limit = target_fps
	visual_effects = target_vfx
	if changed_fps:
		apply_display_settings()
	if changed_vfx:
		apply_visual_settings()
	if changed_prof:
		performance_profile_changed.emit(performance_profile)
	if persist:
		save_settings()
	return true


func get_device_hardware_summary() -> Dictionary:
	var mem_info: Dictionary = OS.get_memory_info()
	var physical_bytes: int = int(mem_info.get("physical", 0))
	var ram_mb: float = float(physical_bytes) / (1024.0 * 1024.0) if physical_bytes > 0 else -1.0
	var adapter_name: String = RenderingServer.get_video_adapter_name()
	var adapter_vendor: String = RenderingServer.get_video_adapter_vendor()
	return {
		"os_name": OS.get_name(),
		"is_mobile_os": OS.has_feature("mobile") or (OS.get_name() in ["Android", "iOS"]),
		"cpu_threads": OS.get_processor_count(),
		"ram_mb": ram_mb,
		"gpu_name": adapter_name if not adapter_name.is_empty() else "UNKNOWN",
		"gpu_vendor": adapter_vendor if not adapter_vendor.is_empty() else "UNKNOWN",
		"physics_tick_hz": Engine.physics_ticks_per_second,
	}


func get_recommended_performance_profile() -> Dictionary:
	var hw: Dictionary = get_device_hardware_summary()
	var ram_mb: float = float(hw["ram_mb"])
	var cores: int = int(hw["cpu_threads"])
	var is_mobile: bool = bool(hw["is_mobile_os"])
	var recommended: int = PerformanceProfile.MEDIUM
	var reason: String = "default_balanced"
	if not is_mobile:
		recommended = PerformanceProfile.HIGH
		reason = "desktop_platform"
	elif ram_mb > 0.0 and ram_mb <= 3200.0:
		recommended = PerformanceProfile.LOW
		reason = "low_ram_mobile"
	elif cores > 0 and cores <= 4:
		recommended = PerformanceProfile.LOW
		reason = "low_core_count_mobile"
	else:
		recommended = PerformanceProfile.MEDIUM
		reason = "mobile_balanced_advisory"
	return {
		"recommended_profile": recommended,
		"reason": reason,
		"auto_applied": false,
		"hardware": hw,
	}


func apply_visual_settings() -> void:
	visual_effects_changed.emit(visual_effects)


func apply_mobile_settings() -> void:
	mobile_settings_changed.emit()


func apply_all_settings() -> void:
	apply_audio_settings()
	apply_display_settings()
	apply_visual_settings()
	apply_mobile_settings()
	performance_profile_changed.emit(performance_profile)


func save_settings() -> Error:
	if performance_profile != PerformanceProfile.CUSTOM:
		performance_profile = resolve_profile_for_settings(fps_limit, visual_effects)
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("audio", "ui_volume", ui_volume)
	config.set_value("audio", "ambience_volume", ambience_volume)
	config.set_value("audio", "mute_all", mute_all)
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "fps_limit", fps_limit)
	config.set_value("graphics", "visual_effects", visual_effects)
	config.set_value("graphics", "camera_shake_enabled", camera_shake_enabled)
	config.set_value("graphics", "reduced_flash", reduced_flash)
	config.set_value("performance", "profile", performance_profile)
	config.set_value("mobile", "mobile_controls_preview", mobile_controls_preview)
	config.set_value("mobile", "auto_aim", auto_aim)
	config.set_value("mobile", "touch_opacity", touch_opacity)
	config.set_value("mobile", "touch_scale", touch_scale)

	var tmp_path: String = SETTINGS_PATH + ".tmp"
	var err: Error = config.save(tmp_path)
	if err == OK:
		var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
		var abs_dst: String = ProjectSettings.globalize_path(SETTINGS_PATH)
		var rename_err: Error = DirAccess.rename_absolute(abs_tmp, abs_dst)
		if rename_err != OK:
			err = config.save(SETTINGS_PATH)
			if FileAccess.file_exists(tmp_path):
				DirAccess.remove_absolute(abs_tmp)
	else:
		err = config.save(SETTINGS_PATH)
	last_save_error = err
	if err != OK:
		push_error("SettingsManager: settings.cfg save failed (Error %d)" % err)
	return err


func load_settings() -> void:
	var config := ConfigFile.new()
	var err: Error = config.load(SETTINGS_PATH)
	if err != OK:
		performance_profile = resolve_profile_for_settings(fps_limit, visual_effects)
		return

	master_volume = clampf(_safe_float(config.get_value("audio", "master_volume", 0.85), 0.85), 0.0, 1.0)
	music_volume = clampf(_safe_float(config.get_value("audio", "music_volume", 0.75), 0.75), 0.0, 1.0)
	sfx_volume = clampf(_safe_float(config.get_value("audio", "sfx_volume", 0.85), 0.85), 0.0, 1.0)
	ui_volume = clampf(_safe_float(config.get_value("audio", "ui_volume", 0.85), 0.85), 0.0, 1.0)
	ambience_volume = clampf(_safe_float(config.get_value("audio", "ambience_volume", 0.75), 0.75), 0.0, 1.0)
	mute_all = _safe_bool(config.get_value("audio", "mute_all", false), false)
	fullscreen = _safe_bool(config.get_value("display", "fullscreen", false), false)
	var default_fps: int = 60
	fps_limit = _safe_int(config.get_value("display", "fps_limit", default_fps), default_fps)
	if not (fps_limit in [0, 30, 60]):
		fps_limit = 60
	visual_effects = clampi(_safe_int(config.get_value("graphics", "visual_effects", VisualQuality.HIGH), VisualQuality.HIGH), 0, 2)
	camera_shake_enabled = _safe_bool(config.get_value("graphics", "camera_shake_enabled", true), true)
	reduced_flash = _safe_bool(config.get_value("graphics", "reduced_flash", false), false)

	performance_profile = _parse_loaded_profile(config, fps_limit, visual_effects)

	mobile_controls_preview = _safe_bool(config.get_value("mobile", "mobile_controls_preview", false), false)
	auto_aim = _safe_bool(config.get_value("mobile", "auto_aim", true), true)
	touch_opacity = clampf(_safe_float(config.get_value("mobile", "touch_opacity", 0.8), 0.8), 0.3, 1.0)
	touch_scale = clampf(_safe_float(config.get_value("mobile", "touch_scale", 1.15), 1.15), 0.75, 1.35)


func _parse_loaded_profile(config: ConfigFile, loaded_fps: int, loaded_vfx: int) -> int:
	if not config.has_section_key("performance", "profile"):
		return resolve_profile_for_settings(loaded_fps, loaded_vfx)
	var raw: Variant = config.get_value("performance", "profile", -1)
	var parsed: int = -1
	if typeof(raw) == TYPE_STRING or typeof(raw) == TYPE_STRING_NAME:
		var s: String = str(raw).strip_edges().to_lower()
		match s:
			"low":
				parsed = PerformanceProfile.LOW
			"medium", "med":
				parsed = PerformanceProfile.MEDIUM
			"high":
				parsed = PerformanceProfile.HIGH
			"custom":
				parsed = PerformanceProfile.CUSTOM
			_:
				if s.is_valid_int():
					parsed = s.to_int()
	else:
		parsed = _safe_int(raw, -1)

	if parsed < PerformanceProfile.LOW or parsed > PerformanceProfile.CUSTOM:
		return resolve_profile_for_settings(loaded_fps, loaded_vfx)
	if parsed == PerformanceProfile.CUSTOM:
		return PerformanceProfile.CUSTOM
	var expected: Dictionary = get_profile_preset(parsed)
	if loaded_fps != int(expected["fps_limit"]) or loaded_vfx != int(expected["visual_effects"]):
		return resolve_profile_for_settings(loaded_fps, loaded_vfx)
	return parsed


func _safe_float(value: Variant, default_val: float) -> float:
	var parsed: float = default_val
	match typeof(value):
		TYPE_FLOAT:
			parsed = value
		TYPE_INT:
			parsed = float(value)
		TYPE_STRING, TYPE_STRING_NAME:
			var s: String = str(value).strip_edges()
			if s.is_valid_float():
				parsed = s.to_float()
	if is_nan(parsed) or is_inf(parsed):
		return default_val
	return parsed


func _safe_int(value: Variant, default_val: int) -> int:
	match typeof(value):
		TYPE_INT:
			return value
		TYPE_FLOAT:
			if is_nan(value) or is_inf(value):
				return default_val
			return int(value)
		TYPE_STRING, TYPE_STRING_NAME:
			var s: String = str(value).strip_edges()
			if s.is_valid_int():
				return s.to_int()
	return default_val


func _safe_bool(value: Variant, default_val: bool) -> bool:
	match typeof(value):
		TYPE_BOOL:
			return value
		TYPE_INT:
			return value != 0
		TYPE_FLOAT:
			if is_nan(value) or is_inf(value):
				return default_val
			return not is_zero_approx(value)
		TYPE_STRING, TYPE_STRING_NAME:
			var s: String = str(value).strip_edges().to_lower()
			if s == "true" or s == "1" or s == "yes":
				return true
			if s == "false" or s == "0" or s == "no":
				return false
	return default_val
