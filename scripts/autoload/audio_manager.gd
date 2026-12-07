extends Node

## Global kiberpank Audio Boshqaruvchisi (Autoload: AudioManager).
## Bus tizimi (Master, Music, SFX, UI, Ambience), silliq Music Crossfade,
## Voice-limit asosidagi SFX/2D/UI Pooling va Pause/SceneTransition integratsiyasini boshqaradi.

signal music_state_changed(new_state: int)
signal bus_volume_changed(bus_name: StringName, linear_value: float)
signal bus_mute_changed(bus_name: StringName, is_muted: bool)
signal sfx_triggered(sound_id: StringName, played_audio: bool, world_pos: Vector2)

const AudioRegistryClass = preload("res://scripts/audio/audio_registry.gd")
const MusicState = AudioRegistryClass.MusicState

const REQUIRED_BUSES: Array[StringName] = [&"Master", &"Music", &"SFX", &"UI", &"Ambience"]

const MAX_SFX_POOL: int = 10
const MAX_SFX_2D_POOL: int = 14
const MAX_LOOP_2D_POOL: int = 5
const MAX_UI_POOL: int = 4

const DESKTOP_SFX_LIMIT: int = 8
const DESKTOP_SFX_2D_LIMIT: int = 12
const DESKTOP_LOOP_2D_LIMIT: int = 4
const MOBILE_SFX_LIMIT: int = 5
const MOBILE_SFX_2D_LIMIT: int = 8
const MOBILE_LOOP_2D_LIMIT: int = 2
const DEFAULT_UI_LIMIT: int = 4
const PAUSE_MUSIC_DUCK_DB: float = -6.0

var registry: AudioRegistryClass = AudioRegistryClass.new()

var _music_player_a: AudioStreamPlayer
var _music_player_b: AudioStreamPlayer
var _active_music_player: AudioStreamPlayer
var _current_music_state: int = MusicState.NONE
var _current_music_id: StringName = &""
var _current_music_base_db: float = 0.0
var _is_paused_ducked: bool = false
var _music_tween: Tween

var _ambience_player_a: AudioStreamPlayer
var _ambience_player_b: AudioStreamPlayer
var _active_ambience_player: AudioStreamPlayer
var _current_ambience_id: StringName = &""
var _ambience_tween: Tween

var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_meta: Array[Dictionary] = []

var _sfx_2d_pool: Array[AudioStreamPlayer2D] = []
var _sfx_2d_meta: Array[Dictionary] = []

var _loop_2d_pool: Array[AudioStreamPlayer2D] = []
var _loop_2d_meta: Array[Dictionary] = []

var _ui_pool: Array[AudioStreamPlayer] = []
var _ui_meta: Array[Dictionary] = []

var _active_sfx_limit: int = DESKTOP_SFX_LIMIT
var _active_sfx_2d_limit: int = DESKTOP_SFX_2D_LIMIT
var _active_loop_2d_limit: int = DESKTOP_LOOP_2D_LIMIT
var _active_ui_limit: int = DEFAULT_UI_LIMIT
var _cooldown_timestamps_msec: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ambience_fade_tweens: Array[Tween] = []
var _has_played_audio: bool = false
var _last_full_stop_usec: int = 0
var _shutdown_done: bool = false

var _cached_player: Node2D = null
var _cached_camera: Camera2D = null
var _cached_viewport: Viewport = null
var _player_lookup_exhausted: bool = false
var _group_lookup_count: int = 0
var _spatial_cache_hits: int = 0
var _spatial_ref_pos: Vector2 = Vector2.ZERO
var _spatial_ref_valid: bool = false
var _loop_owner_slot: Dictionary = {}

var _background_suspended: bool = false
var _saved_music_playing: bool = false
var _saved_music_state: int = MusicState.NONE
var _saved_music_id: StringName = &""
var _saved_music_pos: float = 0.0
var _saved_ambience_playing: bool = false
var _saved_ambience_id: StringName = &""
var _saved_ambience_pos: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_shutdown_done = false
	_rng.randomize()
	ensure_audio_buses()
	_configure_platform_voice_limits()
	_build_music_and_ambience_players()
	_build_audio_pools()
	sync_from_settings_manager()
	var tree: SceneTree = get_tree()
	if tree != null:
		if not tree.node_added.is_connected(_on_tree_node_added):
			tree.node_added.connect(_on_tree_node_added)
		if not tree.node_removed.is_connected(_on_tree_node_removed):
			tree.node_removed.connect(_on_tree_node_removed)


func _on_tree_node_added(node: Node) -> void:
	if node is Camera2D:
		_cached_camera = null
	elif node is CharacterBody2D:
		var script_obj: Variant = node.get_script()
		if (script_obj is Script and (script_obj as Script).get_global_name() == &"Player") or node.name == &"Player":
			_cached_player = node as Node2D
			_player_lookup_exhausted = false
	elif node.is_in_group(&"player") and node is Node2D:
		_cached_player = node as Node2D
		_player_lookup_exhausted = false


func _on_tree_node_removed(node: Node) -> void:
	if node == _cached_player:
		_cached_player = null
		_player_lookup_exhausted = false
	elif node == _cached_camera:
		_cached_camera = null


func invalidate_spatial_cache() -> void:
	_cached_player = null
	_cached_camera = null
	_player_lookup_exhausted = false
	_spatial_ref_valid = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		shutdown_for_exit(true)
	elif what == NOTIFICATION_PREDELETE:
		shutdown_for_exit(false)


func _exit_tree() -> void:
	shutdown_for_exit(true)


func shutdown_for_exit(allow_audio_thread_drain: bool = true) -> void:
	if _shutdown_done and not _has_played_audio:
		return
	_shutdown_done = true
	if _music_tween and _music_tween.is_running():
		_music_tween.kill()
	if _ambience_tween and _ambience_tween.is_running():
		_ambience_tween.kill()
	for t in _ambience_fade_tweens:
		if t and t.is_running():
			t.kill()
	_ambience_fade_tweens.clear()
	_music_tween = null
	_ambience_tween = null

	stop_all_audio(true)
	_release_all_player_streams_unconditionally()
	_cached_player = null
	_cached_camera = null
	_cached_viewport = null
	_loop_owner_slot.clear()
	var tree: SceneTree = get_tree()
	if tree != null:
		if tree.node_added.is_connected(_on_tree_node_added):
			tree.node_added.disconnect(_on_tree_node_added)
		if tree.node_removed.is_connected(_on_tree_node_removed):
			tree.node_removed.disconnect(_on_tree_node_removed)
	if registry != null:
		var empty_keep: Array[String] = []
		registry.release_stream_cache(empty_keep, false)
		registry = null

	if allow_audio_thread_drain and _has_played_audio:
		var elapsed_usec: int = Time.get_ticks_usec() - _last_full_stop_usec if _last_full_stop_usec > 0 else 0
		var rem_msec: int = 120 - int(elapsed_usec / 1000)
		if rem_msec > 0:
			OS.delay_msec(rem_msec)
		_has_played_audio = false


func ensure_audio_buses() -> void:
	for bus_name in REQUIRED_BUSES:
		if bus_name == &"Master":
			continue
		if AudioServer.get_bus_index(bus_name) == -1:
			var new_idx: int = AudioServer.bus_count
			AudioServer.add_bus(new_idx)
			AudioServer.set_bus_name(new_idx, bus_name)
			AudioServer.set_bus_send(new_idx, &"Master")
		else:
			var idx: int = AudioServer.get_bus_index(bus_name)
			if AudioServer.get_bus_send(idx) != &"Master":
				AudioServer.set_bus_send(idx, &"Master")

	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx != -1 and not _bus_has_limiter(master_idx):
		var limiter := AudioEffectLimiter.new()
		limiter.resource_name = "MasterLimiter"
		limiter.ceiling_db = -0.3
		limiter.threshold_db = -1.5
		limiter.soft_clip_db = 2.0
		limiter.soft_clip_ratio = 10.0
		AudioServer.add_bus_effect(master_idx, limiter)


func _bus_has_limiter(bus_idx: int) -> bool:
	var count: int = AudioServer.get_bus_effect_count(bus_idx)
	for i in range(count):
		if AudioServer.get_bus_effect(bus_idx, i) is AudioEffectLimiter:
			return true
	return false


func _configure_platform_voice_limits() -> void:
	var is_desktop: bool = OS.get_name() in ["Windows", "Linux", "macOS"]
	if is_desktop and not OS.has_feature("mobile"):
		set_voice_limits(DESKTOP_SFX_LIMIT, DESKTOP_SFX_2D_LIMIT, DEFAULT_UI_LIMIT, DESKTOP_LOOP_2D_LIMIT)
	else:
		set_voice_limits(MOBILE_SFX_LIMIT, MOBILE_SFX_2D_LIMIT, DEFAULT_UI_LIMIT, MOBILE_LOOP_2D_LIMIT)


func set_voice_limits(sfx_limit: int, sfx_2d_limit: int, ui_limit: int = DEFAULT_UI_LIMIT, loop_2d_limit: int = DESKTOP_LOOP_2D_LIMIT) -> void:
	_active_sfx_limit = clampi(sfx_limit, 1, MAX_SFX_POOL)
	_active_sfx_2d_limit = clampi(sfx_2d_limit, 1, MAX_SFX_2D_POOL)
	_active_loop_2d_limit = clampi(loop_2d_limit, 1, MAX_LOOP_2D_POOL)
	_active_ui_limit = clampi(ui_limit, 1, MAX_UI_POOL)


func get_voice_limits() -> Dictionary:
	return {
		"sfx": _active_sfx_limit,
		"sfx_2d": _active_sfx_2d_limit,
		"loop_2d": _active_loop_2d_limit,
		"ui": _active_ui_limit,
	}


func _build_music_and_ambience_players() -> void:
	_music_player_a = AudioStreamPlayer.new()
	_music_player_a.name = "MusicPlayerA"
	_music_player_a.bus = &"Music"
	_music_player_a.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_player_a)

	_music_player_b = AudioStreamPlayer.new()
	_music_player_b.name = "MusicPlayerB"
	_music_player_b.bus = &"Music"
	_music_player_b.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_player_b)
	_active_music_player = _music_player_a

	_ambience_player_a = AudioStreamPlayer.new()
	_ambience_player_a.name = "AmbiencePlayerA"
	_ambience_player_a.bus = &"Ambience"
	_ambience_player_a.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_ambience_player_a)

	_ambience_player_b = AudioStreamPlayer.new()
	_ambience_player_b.name = "AmbiencePlayerB"
	_ambience_player_b.bus = &"Ambience"
	_ambience_player_b.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_ambience_player_b)
	_active_ambience_player = _ambience_player_a


func _build_audio_pools() -> void:
	for i in range(MAX_SFX_POOL):
		var p := AudioStreamPlayer.new()
		p.name = "SfxPool_%d" % i
		p.bus = &"SFX"
		p.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(p)
		_sfx_pool.append(p)
		_sfx_meta.append({"id": &"", "priority": 0, "started_msec": 0})

	for i in range(MAX_SFX_2D_POOL):
		var p2d := AudioStreamPlayer2D.new()
		p2d.name = "Sfx2DPool_%d" % i
		p2d.bus = &"SFX"
		p2d.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(p2d)
		_sfx_2d_pool.append(p2d)
		_sfx_2d_meta.append({"id": &"", "priority": 0, "started_msec": 0})

	for i in range(MAX_LOOP_2D_POOL):
		var lp2d := AudioStreamPlayer2D.new()
		lp2d.name = "Loop2DPool_%d" % i
		lp2d.bus = &"SFX"
		lp2d.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(lp2d)
		_loop_2d_pool.append(lp2d)
		_loop_2d_meta.append({"id": &"", "owner_key": &"", "priority": 0, "started_msec": 0})

	for i in range(MAX_UI_POOL):
		var uip := AudioStreamPlayer.new()
		uip.name = "UiPool_%d" % i
		uip.bus = &"UI"
		uip.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(uip)
		_ui_pool.append(uip)
		_ui_meta.append({"id": &"", "priority": 0, "started_msec": 0})


func sync_from_settings_manager() -> void:
	var sm: Node = get_node_or_null("/root/SettingsManager")
	if sm != null and sm.has_method("apply_audio_settings"):
		sm.call("apply_audio_settings")


func linear_to_safe_db(linear_value: float) -> float:
	var clamped: float = clampf(linear_value, 0.0, 1.0)
	if clamped <= 0.001:
		return -80.0
	return linear_to_db(clamped)


func set_bus_volume(bus_name: StringName, linear_value: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	var clamped: float = clampf(linear_value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(bus_idx, linear_to_safe_db(clamped))

	if bus_name == &"Master":
		var sm: Node = get_node_or_null("/root/SettingsManager")
		var global_mute: bool = bool(sm.get("mute_all")) if sm != null else false
		AudioServer.set_bus_mute(bus_idx, global_mute or clamped <= 0.001)
	else:
		AudioServer.set_bus_mute(bus_idx, clamped <= 0.001)

	bus_volume_changed.emit(bus_name, clamped)


func set_bus_mute(bus_name: StringName, muted: bool) -> void:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	AudioServer.set_bus_mute(bus_idx, muted)
	bus_mute_changed.emit(bus_name, muted)


func get_current_music_state() -> int:
	return _current_music_state


func get_current_ambience_id() -> StringName:
	return _current_ambience_id


func play_music(state_or_id: Variant, fade_duration: float = 0.8, restart_if_same: bool = false) -> bool:
	if _shutdown_done or registry == null:
		return false
	var target_state: int = MusicState.NONE
	var entry: Dictionary = {}
	if state_or_id is int:
		target_state = int(state_or_id)
		entry = registry.get_music_entry(target_state)
	else:
		var track_id: StringName = StringName(str(state_or_id))
		target_state = registry.find_music_state_by_id(track_id)
		entry = registry.get_music_entry(track_id)

	var target_id: StringName = entry.get("id", &"")
	if not restart_if_same and target_state != MusicState.NONE and _current_music_state == target_state and _current_music_id == target_id:
		return _active_music_player != null and _active_music_player.playing

	_current_music_state = target_state
	_current_music_id = target_id
	_current_music_base_db = float(entry.get("volume_db", 0.0))
	music_state_changed.emit(int(_current_music_state))

	var stream: AudioStream = registry.resolve_stream(entry)
	if stream == null:
		if _background_suspended:
			_saved_music_playing = false
			_saved_music_state = MusicState.NONE
			_saved_music_id = &""
			return false
		_fade_out_all_music(fade_duration)
		return false

	var should_loop: bool = bool(entry.get("loop", true))
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = should_loop
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = should_loop

	if _background_suspended:
		_saved_music_state = _current_music_state
		_saved_music_id = _current_music_id
		_saved_music_pos = 0.0
		_saved_music_playing = true
		if _active_music_player != null:
			_active_music_player.stop()
			_active_music_player.stream = stream
			_active_music_player.stream_paused = true
		return true

	var effective_db: float = _current_music_base_db + (PAUSE_MUSIC_DUCK_DB if _is_paused_ducked else 0.0)
	crossfade_music(stream, effective_db, fade_duration)
	return true


func stop_music(fade_duration: float = 0.5) -> void:
	_current_music_state = MusicState.NONE
	_current_music_id = &""
	music_state_changed.emit(int(_current_music_state))
	_fade_out_all_music(fade_duration)


func crossfade_music(stream: AudioStream, target_volume_db: float = 0.0, fade_duration: float = 0.8) -> void:
	if _shutdown_done:
		return
	if stream == null:
		_fade_out_all_music(fade_duration)
		return

	if _music_tween and _music_tween.is_running():
		_music_tween.kill()

	if _active_music_player != null and _active_music_player.stream == stream and _active_music_player.playing:
		var other_player: AudioStreamPlayer = _music_player_b if _active_music_player == _music_player_a else _music_player_a
		if other_player != null and other_player.playing:
			other_player.stop()
			other_player.stream = null
		if absf(_active_music_player.volume_db - target_volume_db) > 0.05:
			if fade_duration <= 0.01:
				_active_music_player.volume_db = target_volume_db
			else:
				_music_tween = create_tween()
				_music_tween.tween_property(_active_music_player, "volume_db", target_volume_db, minf(0.35, fade_duration)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		return

	var incoming: AudioStreamPlayer = _music_player_b if _active_music_player == _music_player_a else _music_player_a
	var outgoing: AudioStreamPlayer = _active_music_player
	_active_music_player = incoming

	_has_played_audio = true
	incoming.stream = stream
	if fade_duration <= 0.01:
		if outgoing != null:
			outgoing.stop()
			outgoing.stream = null
		incoming.volume_db = target_volume_db
		incoming.play()
		return

	incoming.volume_db = -48.0
	incoming.play()

	_music_tween = create_tween()
	_music_tween.tween_property(incoming, "volume_db", target_volume_db, fade_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if outgoing != null and outgoing.playing:
		_music_tween.parallel().tween_property(outgoing, "volume_db", -60.0, fade_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_music_tween.tween_callback(func() -> void:
		if outgoing != null and outgoing != _active_music_player:
			outgoing.stop()
			outgoing.stream = null
	)


func _fade_out_all_music(duration: float) -> void:
	if _music_tween and _music_tween.is_running():
		_music_tween.kill()
	var playing_players: Array[AudioStreamPlayer] = []
	for p in [_music_player_a, _music_player_b]:
		if p != null and p.playing:
			playing_players.append(p)
	if playing_players.is_empty():
		return
	if duration <= 0.01:
		for p in playing_players:
			p.stop()
			p.stream = null
		return
	_music_tween = create_tween()
	for idx in range(playing_players.size()):
		var p: AudioStreamPlayer = playing_players[idx]
		if idx == 0:
			_music_tween.tween_property(p, "volume_db", -60.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		else:
			_music_tween.parallel().tween_property(p, "volume_db", -60.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_music_tween.tween_callback(func() -> void:
		for p in playing_players:
			if is_instance_valid(p):
				p.stop()
				p.stream = null
	)


func play_ambience(ambience_id: StringName, fade_duration: float = 0.8) -> bool:
	if _shutdown_done or registry == null:
		return false
	if _background_suspended:
		_current_ambience_id = ambience_id
		_saved_ambience_id = ambience_id
		_saved_ambience_pos = 0.0
		_saved_ambience_playing = true
		return false
	if _current_ambience_id == ambience_id and _active_ambience_player != null and _active_ambience_player.playing:
		return true

	_current_ambience_id = ambience_id
	var entry: Dictionary = registry.get_ambience_entry(ambience_id)
	var stream: AudioStream = registry.resolve_stream(entry)
	if stream == null:
		stop_ambience(fade_duration)
		_current_ambience_id = ambience_id
		return false

	var target_db: float = float(entry.get("volume_db", -6.0))
	var incoming: AudioStreamPlayer = _ambience_player_b if _active_ambience_player == _ambience_player_a else _ambience_player_a
	var outgoing: AudioStreamPlayer = _active_ambience_player
	_active_ambience_player = incoming

	if _ambience_tween and _ambience_tween.is_running():
		_ambience_tween.kill()

	_has_played_audio = true
	incoming.stream = stream
	if fade_duration <= 0.01:
		if outgoing != null:
			outgoing.stop()
			outgoing.stream = null
		incoming.volume_db = target_db
		incoming.play()
		return true

	incoming.volume_db = -60.0
	incoming.play()
	_ambience_tween = create_tween()
	_ambience_tween.tween_property(incoming, "volume_db", target_db, fade_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if outgoing != null and outgoing.playing:
		_ambience_tween.parallel().tween_property(outgoing, "volume_db", -60.0, fade_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_ambience_tween.tween_callback(func() -> void:
		if outgoing != null and outgoing != _active_ambience_player:
			outgoing.stop()
			outgoing.stream = null
	)
	return true


func stop_ambience(fade_duration: float = 0.5) -> void:
	_current_ambience_id = &""
	if _ambience_tween and _ambience_tween.is_running():
		_ambience_tween.kill()
	for old_t in _ambience_fade_tweens:
		if old_t and old_t.is_running():
			old_t.kill()
	_ambience_fade_tweens.clear()
	for p in [_ambience_player_a, _ambience_player_b]:
		if p != null and p.playing:
			if fade_duration <= 0.01:
				p.stop()
				p.stream = null
			else:
				var t: Tween = create_tween()
				_ambience_fade_tweens.append(t)
				t.tween_property(p, "volume_db", -60.0, fade_duration)
				t.tween_callback(func() -> void:
					if is_instance_valid(p):
						p.stop()
						p.stream = null
				)


func play_sfx(
	sound_id: StringName,
	volume_offset_db: float = 0.0,
	pitch_scale_override: float = -1.0,
	priority_override: int = -1
) -> bool:
	if _shutdown_done or _background_suspended or registry == null:
		return false
	var canonical_id: StringName = registry.canonical_sfx_id(sound_id)
	var entry: Dictionary = registry.get_sfx_entry(canonical_id)
	return _play_from_pooled_entry(canonical_id, entry, _sfx_pool, _sfx_meta, _active_sfx_limit, volume_offset_db, pitch_scale_override, priority_override, true)


func play_sfx_at(
	sound_id: StringName,
	world_pos: Vector2,
	volume_offset_db: float = 0.0,
	pitch_scale_override: float = -1.0,
	priority_override: int = -1,
	max_distance: float = -1.0
) -> bool:
	if _shutdown_done or _background_suspended or registry == null:
		return false
	var canonical_id: StringName = registry.canonical_sfx_id(sound_id)
	var entry: Dictionary = registry.get_sfx_entry(canonical_id)
	if entry.is_empty():
		return false
	if not _check_cooldown(canonical_id, float(entry.get("cooldown", 0.0))):
		return false

	if not registry.has_audio_file(entry, canonical_id):
		_mark_cooldown(canonical_id)
		sfx_triggered.emit(canonical_id, false, world_pos)
		return false

	var priority: int = priority_override if priority_override >= 0 else int(entry.get("priority", 5))
	var effective_max_distance: float = max_distance if max_distance > 0.0 else float(entry.get("max_distance", 1400.0))
	if not _is_within_spatial_range(world_pos, effective_max_distance, priority):
		return false

	var stream: AudioStream = registry.resolve_stream(entry, _rng, canonical_id)
	if stream == null:
		_mark_cooldown(canonical_id)
		sfx_triggered.emit(canonical_id, false, world_pos)
		return false

	var max_poly: int = int(entry.get("max_polyphony", 4))
	var slot_idx: int = _acquire_pool_slot(_sfx_2d_pool, _sfx_2d_meta, _active_sfx_2d_limit, canonical_id, priority, max_poly)
	if slot_idx == -1:
		return false

	var player: AudioStreamPlayer2D = _sfx_2d_pool[slot_idx]
	_has_played_audio = true
	player.global_position = world_pos
	player.max_distance = effective_max_distance
	player.bus = StringName(str(entry.get("bus", &"SFX")))
	player.stream = stream
	player.stream_paused = false
	player.volume_db = clampf(float(entry.get("volume_db", 0.0)) + volume_offset_db, -80.0, 6.0)
	player.pitch_scale = _pick_pitch(entry, pitch_scale_override)
	player.play()

	_sfx_2d_meta[slot_idx] = {"id": canonical_id, "priority": priority, "started_msec": Time.get_ticks_msec()}
	_mark_cooldown(canonical_id)
	sfx_triggered.emit(canonical_id, true, world_pos)
	return true


func start_loop_2d(
	sound_id: StringName,
	owner_key: Variant,
	world_pos: Vector2,
	volume_offset_db: float = 0.0
) -> bool:
	if _shutdown_done or _background_suspended or registry == null:
		return false
	var canonical_id: StringName = registry.canonical_sfx_id(sound_id)
	var entry: Dictionary = registry.get_sfx_entry(canonical_id)
	if entry.is_empty():
		return false

	var existing_slot: int = int(_loop_owner_slot.get(owner_key, -1))
	var cap: int = mini(_active_loop_2d_limit, _loop_2d_pool.size())
	if existing_slot >= 0 and existing_slot < cap:
		var m_ex: Dictionary = _loop_2d_meta[existing_slot]
		if m_ex.get("owner_key", null) == owner_key and m_ex.get("id", &"") == canonical_id and _loop_2d_pool[existing_slot].playing:
			if not _loop_2d_pool[existing_slot].global_position.is_equal_approx(world_pos):
				_loop_2d_pool[existing_slot].global_position = world_pos
			return true

	if not registry.has_audio_file(entry, canonical_id):
		sfx_triggered.emit(canonical_id, false, world_pos)
		return false

	var priority: int = int(entry.get("priority", 4))
	var max_poly: int = int(entry.get("max_polyphony", 2))
	var effective_max_distance: float = float(entry.get("max_distance", 1200.0))
	if not _is_within_spatial_range(world_pos, effective_max_distance, priority):
		return false

	var stream: AudioStream = registry.resolve_stream(entry, _rng, canonical_id)
	if stream == null:
		sfx_triggered.emit(canonical_id, false, world_pos)
		return false
	if stream is AudioStreamWAV and bool(entry.get("loop", true)):
		var wav := stream as AudioStreamWAV
		if wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			var bytes_per_sample: int = 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
			var divisor: int = maxi(1, bytes_per_sample * (2 if wav.stereo else 1))
			if wav.format == AudioStreamWAV.FORMAT_16_BITS or wav.format == AudioStreamWAV.FORMAT_8_BITS:
				wav.loop_end = wav.data.size() / divisor

	var slot_idx: int = _acquire_loop_slot(canonical_id, priority, max_poly, world_pos)
	if slot_idx == -1:
		return false

	var prev_owner: Variant = _loop_2d_meta[slot_idx].get("owner_key", null)
	if prev_owner != null and _loop_owner_slot.get(prev_owner, -1) == slot_idx:
		_loop_owner_slot.erase(prev_owner)

	var player: AudioStreamPlayer2D = _loop_2d_pool[slot_idx]
	_has_played_audio = true
	player.global_position = world_pos
	player.max_distance = effective_max_distance
	player.bus = StringName(str(entry.get("bus", &"SFX")))
	player.stream = stream
	player.stream_paused = false
	player.volume_db = clampf(float(entry.get("volume_db", 0.0)) + volume_offset_db, -80.0, 6.0)
	player.pitch_scale = _pick_pitch(entry, -1.0)
	player.play()

	_loop_2d_meta[slot_idx] = {
		"id": canonical_id,
		"owner_key": owner_key,
		"priority": priority,
		"started_msec": Time.get_ticks_msec(),
	}
	_loop_owner_slot[owner_key] = slot_idx
	sfx_triggered.emit(canonical_id, true, world_pos)
	return true


func update_loop_2d_position(owner_key: Variant, world_pos: Vector2) -> void:
	var idx: int = int(_loop_owner_slot.get(owner_key, -1))
	if idx >= 0 and idx < _loop_2d_pool.size() and _loop_2d_pool[idx].playing:
		if not _loop_2d_pool[idx].global_position.is_equal_approx(world_pos):
			_loop_2d_pool[idx].global_position = world_pos


func stop_loop_2d(owner_key: Variant) -> void:
	var idx: int = int(_loop_owner_slot.get(owner_key, -1))
	if idx >= 0 and idx < _loop_2d_pool.size():
		_loop_2d_pool[idx].stop()
		_loop_2d_pool[idx].stream_paused = false
		_loop_2d_pool[idx].stream = null
		_loop_2d_meta[idx] = {"id": &"", "owner_key": null, "priority": 0, "started_msec": 0}
	_loop_owner_slot.erase(owner_key)


func stop_all_loops(preserve_ids: Array[StringName] = []) -> void:
	for i in range(_loop_2d_pool.size()):
		var cur_id: StringName = _loop_2d_meta[i].get("id", &"")
		if cur_id != &"" and cur_id in preserve_ids:
			continue
		var cur_owner: Variant = _loop_2d_meta[i].get("owner_key", null)
		if cur_owner != null:
			_loop_owner_slot.erase(cur_owner)
		_loop_2d_pool[i].stop()
		_loop_2d_pool[i].stream_paused = false
		_loop_2d_pool[i].stream = null
		_loop_2d_meta[i] = {"id": &"", "owner_key": null, "priority": 0, "started_msec": 0}


func get_active_loop_count() -> int:
	var count: int = 0
	for p in _loop_2d_pool:
		if p.playing:
			count += 1
	return count


func _acquire_loop_slot(sound_id: StringName, incoming_priority: int, max_polyphony: int, world_pos: Vector2) -> int:
	var cap: int = mini(_active_loop_2d_limit, _loop_2d_pool.size())
	var same_id_indices: Array[int] = []
	for i in range(cap):
		if _loop_2d_pool[i].playing and _loop_2d_meta[i].get("id", &"") == sound_id:
			same_id_indices.append(i)

	if same_id_indices.size() >= max_polyphony:
		var farthest_idx: int = same_id_indices[0]
		if _update_spatial_reference_vec():
			var ref_pos: Vector2 = _spatial_ref_pos
			var max_d: float = -1.0
			for si in same_id_indices:
				var d: float = _loop_2d_pool[si].global_position.distance_squared_to(ref_pos)
				if d > max_d:
					max_d = d
					farthest_idx = si
			if world_pos.distance_squared_to(ref_pos) >= max_d:
				return -1
		_loop_2d_pool[farthest_idx].stop()
		return farthest_idx

	for i in range(cap):
		if not _loop_2d_pool[i].playing:
			return i

	var victim_idx: int = -1
	var victim_prio: int = incoming_priority + 1
	var victim_started: int = 2147483647
	for i in range(cap):
		var p: int = int(_loop_2d_meta[i].get("priority", 0))
		var sm: int = int(_loop_2d_meta[i].get("started_msec", 0))
		if p < victim_prio or (p == victim_prio and sm < victim_started):
			victim_prio = p
			victim_started = sm
			victim_idx = i
	if victim_idx != -1 and victim_prio <= incoming_priority:
		_loop_2d_pool[victim_idx].stop()
		return victim_idx
	return -1


func _update_spatial_reference_vec() -> bool:
	if _cached_viewport == null or not is_instance_valid(_cached_viewport):
		_cached_viewport = get_viewport()

	if _cached_camera != null:
		if is_instance_valid(_cached_camera) and _cached_camera.is_inside_tree() and _cached_camera.enabled and _cached_camera.is_current():
			_spatial_ref_pos = _cached_camera.get_screen_center_position()
			_spatial_ref_valid = true
			_spatial_cache_hits += 1
			return true
		_cached_camera = null

	if _cached_viewport != null:
		var cam: Camera2D = _cached_viewport.get_camera_2d()
		if cam != null and is_instance_valid(cam) and cam.enabled:
			_cached_camera = cam
			_spatial_ref_pos = cam.get_screen_center_position()
			_spatial_ref_valid = true
			_spatial_cache_hits += 1
			return true

	if _cached_player != null:
		if is_instance_valid(_cached_player) and _cached_player.is_inside_tree():
			_spatial_ref_pos = _cached_player.global_position
			_spatial_ref_valid = true
			_spatial_cache_hits += 1
			return true
		_cached_player = null
		_player_lookup_exhausted = false

	if not _player_lookup_exhausted:
		var tree: SceneTree = get_tree()
		if tree != null:
			_group_lookup_count += 1
			var players: Array[Node] = tree.get_nodes_in_group(&"player")
			for n in players:
				if n is Node2D and is_instance_valid(n) and n.is_inside_tree():
					_cached_player = n as Node2D
					_spatial_ref_pos = _cached_player.global_position
					_spatial_ref_valid = true
					return true
			_player_lookup_exhausted = true

	_spatial_ref_valid = false
	_spatial_ref_pos = Vector2.ZERO
	return false


func _get_spatial_reference_pos() -> Dictionary:
	var valid: bool = _update_spatial_reference_vec()
	return {"valid": valid, "pos": _spatial_ref_pos}


func _is_within_spatial_range(world_pos: Vector2, max_dist: float, priority: int) -> bool:
	if priority >= 9:
		return true
	if not _update_spatial_reference_vec():
		return true
	var limit: float = max_dist * 1.15
	return world_pos.distance_squared_to(_spatial_ref_pos) <= limit * limit


func play_ui(sound_id: StringName, volume_offset_db: float = 0.0) -> bool:
	if _shutdown_done or _background_suspended or registry == null:
		return false
	var entry: Dictionary = registry.get_ui_entry(sound_id)
	return _play_from_pooled_entry(sound_id, entry, _ui_pool, _ui_meta, _active_ui_limit, volume_offset_db, -1.0, -1, false)


func _play_from_pooled_entry(
	sound_id: StringName,
	entry: Dictionary,
	pool: Array[AudioStreamPlayer],
	meta: Array[Dictionary],
	active_limit: int,
	volume_offset_db: float,
	pitch_scale_override: float,
	priority_override: int,
	emit_sfx_signal: bool = true
) -> bool:
	if entry.is_empty():
		return false
	if not _check_cooldown(sound_id, float(entry.get("cooldown", 0.0))):
		return false

	var stream: AudioStream = registry.resolve_stream(entry, _rng, sound_id)
	if stream == null:
		_mark_cooldown(sound_id)
		if emit_sfx_signal:
			sfx_triggered.emit(sound_id, false, Vector2.ZERO)
		return false

	var priority: int = priority_override if priority_override >= 0 else int(entry.get("priority", 5))
	var max_poly: int = int(entry.get("max_polyphony", 4))
	var slot_idx: int = _acquire_pool_slot(pool, meta, active_limit, sound_id, priority, max_poly)
	if slot_idx == -1:
		return false

	var player: AudioStreamPlayer = pool[slot_idx]
	_has_played_audio = true
	player.bus = StringName(str(entry.get("bus", &"SFX")))
	player.stream = stream
	player.stream_paused = false
	player.volume_db = clampf(float(entry.get("volume_db", 0.0)) + volume_offset_db, -80.0, 6.0)
	player.pitch_scale = _pick_pitch(entry, pitch_scale_override)
	player.play()

	meta[slot_idx] = {"id": sound_id, "priority": priority, "started_msec": Time.get_ticks_msec()}
	_mark_cooldown(sound_id)
	if emit_sfx_signal:
		sfx_triggered.emit(sound_id, true, Vector2.ZERO)
	return true


func _pick_pitch(entry: Dictionary, override_val: float) -> float:
	if override_val > 0.0:
		return clampf(override_val, 0.5, 2.0)
	var pmin: float = float(entry.get("pitch_min", 1.0))
	var pmax: float = float(entry.get("pitch_max", 1.0))
	if is_equal_approx(pmin, pmax):
		return pmin
	return _rng.randf_range(pmin, pmax)


func _check_cooldown(sound_id: StringName, cooldown_sec: float) -> bool:
	if cooldown_sec <= 0.0:
		return true
	var last_msec: int = int(_cooldown_timestamps_msec.get(sound_id, -999999))
	var now_msec: int = Time.get_ticks_msec()
	return (now_msec - last_msec) >= int(cooldown_sec * 1000.0)


func _mark_cooldown(sound_id: StringName) -> void:
	_cooldown_timestamps_msec[sound_id] = Time.get_ticks_msec()


func _acquire_pool_slot(
	pool: Array,
	meta: Array[Dictionary],
	active_limit: int,
	sound_id: StringName,
	incoming_priority: int,
	max_polyphony: int
) -> int:
	var cap: int = mini(active_limit, pool.size())
	var same_id_indices: Array[int] = []
	var oldest_same_idx: int = -1
	var oldest_same_msec: int = 2147483647

	for i in range(cap):
		var slot = pool[i]
		if slot.playing:
			var m: Dictionary = meta[i]
			if m.get("id", &"") == sound_id:
				same_id_indices.append(i)
				var smsec: int = int(m.get("started_msec", 0))
				if smsec < oldest_same_msec:
					oldest_same_msec = smsec
					oldest_same_idx = i

	if same_id_indices.size() >= max_polyphony and oldest_same_idx != -1:
		pool[oldest_same_idx].stop()
		return oldest_same_idx

	for i in range(cap):
		if not pool[i].playing:
			return i

	# Hamma ovoz kanallari band bo'lsa, faqat pastroq yoki teng ustuvorlikdagi eng eski slotni almashtir.
	var victim_idx: int = -1
	var victim_priority: int = incoming_priority + 1
	var victim_started: int = 2147483647

	for i in range(cap):
		var m: Dictionary = meta[i]
		var prio: int = int(m.get("priority", 0))
		var smsec: int = int(m.get("started_msec", 0))
		if prio < victim_priority or (prio == victim_priority and smsec < victim_started):
			victim_priority = prio
			victim_started = smsec
			victim_idx = i

	if victim_idx != -1 and victim_priority <= incoming_priority:
		pool[victim_idx].stop()
		return victim_idx
	return -1


## Pool slotlarini sinov yoki diagnostika uchun to'g'ridan-to'g'ri ishlatish (AudioRegistry stream siz).
func acquire_test_slot(sound_id: StringName, priority: int, max_polyphony: int = 4) -> int:
	return _acquire_pool_slot(_sfx_pool, _sfx_meta, _active_sfx_limit, sound_id, priority, max_polyphony)


func get_active_sfx_count() -> int:
	var count: int = 0
	for p in _sfx_pool:
		if p.playing:
			count += 1
	for p2d in _sfx_2d_pool:
		if p2d.playing:
			count += 1
	for lp2d in _loop_2d_pool:
		if lp2d.playing:
			count += 1
	return count


func get_pool_capacities() -> Dictionary:
	return {
		"sfx_capacity": _sfx_pool.size(),
		"sfx_2d_capacity": _sfx_2d_pool.size(),
		"loop_2d_capacity": _loop_2d_pool.size(),
		"ui_capacity": _ui_pool.size(),
		"sfx_limit": _active_sfx_limit,
		"sfx_2d_limit": _active_sfx_2d_limit,
		"loop_2d_limit": _active_loop_2d_limit,
		"ui_limit": _active_ui_limit,
	}


func clear_transient_sfx(preserve_ids: Array[StringName] = []) -> void:
	for i in range(_sfx_pool.size()):
		var cur_id: StringName = _sfx_meta[i].get("id", &"")
		if cur_id != &"" and cur_id in preserve_ids:
			continue
		_sfx_pool[i].stop()
		_sfx_pool[i].stream_paused = false
		_sfx_pool[i].stream = null
		_sfx_meta[i] = {"id": &"", "priority": 0, "started_msec": 0}
	for i in range(_sfx_2d_pool.size()):
		var cur_2d_id: StringName = _sfx_2d_meta[i].get("id", &"")
		if cur_2d_id != &"" and cur_2d_id in preserve_ids:
			continue
		_sfx_2d_pool[i].stop()
		_sfx_2d_pool[i].stream_paused = false
		_sfx_2d_pool[i].stream = null
		_sfx_2d_meta[i] = {"id": &"", "priority": 0, "started_msec": 0}
	stop_all_loops(preserve_ids)
	if preserve_ids.is_empty():
		_cooldown_timestamps_msec.clear()


func stop_all_audio(include_music: bool = true) -> void:
	clear_transient_sfx()
	for i in range(_ui_pool.size()):
		_ui_pool[i].stop()
		_ui_pool[i].stream = null
		_ui_meta[i] = {"id": &"", "priority": 0, "started_msec": 0}
	stop_ambience(0.0)
	if include_music:
		stop_music(0.0)
		_release_all_player_streams_unconditionally()
		_last_full_stop_usec = Time.get_ticks_usec()


func _release_all_player_streams_unconditionally() -> void:
	for p in [_music_player_a, _music_player_b, _ambience_player_a, _ambience_player_b]:
		if p != null and is_instance_valid(p):
			p.stop()
			p.stream = null
	for arr in [_sfx_pool, _sfx_2d_pool, _loop_2d_pool, _ui_pool]:
		for pl in arr:
			if pl != null and is_instance_valid(pl):
				pl.stop()
				pl.stream = null


# --- Sahna, Pause va Jangovar Hayot Tsikli Boshqaruvi ---

func is_background_suspended() -> bool:
	return _background_suspended


func suspend_for_background() -> void:
	if _background_suspended or _shutdown_done:
		return
	_background_suspended = true

	if _music_tween and _music_tween.is_running():
		_music_tween.kill()
		_music_tween = null
	if _ambience_tween and _ambience_tween.is_running():
		_ambience_tween.kill()
		_ambience_tween = null
	for t in _ambience_fade_tweens:
		if t and t.is_running():
			t.kill()
	_ambience_fade_tweens.clear()

	_saved_music_state = _current_music_state
	_saved_music_id = _current_music_id
	_saved_music_playing = false
	_saved_music_pos = 0.0
	if _active_music_player != null and _active_music_player.stream != null and _active_music_player.playing:
		_saved_music_playing = true
		_saved_music_pos = _active_music_player.get_playback_position()
		_active_music_player.stream_paused = true
	elif _current_music_state != MusicState.NONE and _active_music_player != null and _active_music_player.stream != null:
		_saved_music_playing = true
		_active_music_player.stream_paused = true

	var inactive_music: AudioStreamPlayer = _music_player_b if _active_music_player == _music_player_a else _music_player_a
	if inactive_music != null:
		inactive_music.stop()
		inactive_music.stream_paused = false
		inactive_music.stream = null

	_saved_ambience_id = _current_ambience_id
	_saved_ambience_playing = false
	_saved_ambience_pos = 0.0
	if _active_ambience_player != null and _active_ambience_player.stream != null and _active_ambience_player.playing:
		_saved_ambience_playing = true
		_saved_ambience_pos = _active_ambience_player.get_playback_position()
		_active_ambience_player.stream_paused = true
	var inactive_amb: AudioStreamPlayer = _ambience_player_b if _active_ambience_player == _ambience_player_a else _ambience_player_a
	if inactive_amb != null:
		inactive_amb.stop()
		inactive_amb.stream_paused = false
		inactive_amb.stream = null

	# Vaqtinchalik one-shot SFX va UI tovushlarini tozalaymiz; Loop2D larni esa faqat aktivlarini pauzada saqlaymiz
	for i in range(_sfx_pool.size()):
		_sfx_pool[i].stop()
		_sfx_pool[i].stream_paused = false
		_sfx_pool[i].stream = null
		_sfx_meta[i] = {"id": &"", "priority": 0, "started_msec": 0}
	for i in range(_sfx_2d_pool.size()):
		_sfx_2d_pool[i].stop()
		_sfx_2d_pool[i].stream_paused = false
		_sfx_2d_pool[i].stream = null
		_sfx_2d_meta[i] = {"id": &"", "priority": 0, "started_msec": 0}
	for i in range(_ui_pool.size()):
		_ui_pool[i].stop()
		_ui_pool[i].stream_paused = false
		_ui_pool[i].stream = null
		_ui_meta[i] = {"id": &"", "priority": 0, "started_msec": 0}
	for i in range(_loop_2d_pool.size()):
		var lp: AudioStreamPlayer2D = _loop_2d_pool[i]
		if lp.playing:
			lp.stream_paused = true
		else:
			lp.stop()
			lp.stream_paused = false
			lp.stream = null
			var cur_owner: Variant = _loop_2d_meta[i].get("owner_key", null)
			if cur_owner != null:
				_loop_owner_slot.erase(cur_owner)
			_loop_2d_meta[i] = {"id": &"", "owner_key": null, "priority": 0, "started_msec": 0}

	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, true)


func resume_from_background() -> void:
	if not _background_suspended or _shutdown_done:
		return
	_background_suspended = false

	var master_idx: int = AudioServer.get_bus_index(&"Master")
	if master_idx != -1:
		var sm: Node = get_node_or_null("/root/SettingsManager")
		var user_mute: bool = false
		var user_vol: float = 0.85
		if sm != null:
			user_mute = bool(sm.get("mute_all"))
			user_vol = float(sm.get("master_volume"))
		AudioServer.set_bus_mute(master_idx, user_mute or user_vol <= 0.001)

	var inactive_music: AudioStreamPlayer = _music_player_b if _active_music_player == _music_player_a else _music_player_a
	if inactive_music != null:
		inactive_music.stop()
		inactive_music.stream_paused = false
		inactive_music.stream = null

	if _saved_music_playing and _current_music_state != MusicState.NONE:
		var target_db: float = _current_music_base_db + (PAUSE_MUSIC_DUCK_DB if _is_paused_ducked else 0.0)
		if _active_music_player != null and _active_music_player.stream != null and _current_music_state == _saved_music_state:
			_active_music_player.volume_db = target_db
			_active_music_player.stream_paused = false
			if not _active_music_player.playing:
				_active_music_player.play(_saved_music_pos)
		else:
			play_music(_current_music_state, 0.25, true)
	elif _active_music_player != null:
		_active_music_player.stream_paused = false

	var tree: SceneTree = get_tree()
	var tree_paused: bool = tree != null and tree.paused
	if not tree_paused:
		_set_gameplay_pools_paused(false)


func _set_gameplay_pools_paused(paused_state: bool) -> void:
	for p in [_ambience_player_a, _ambience_player_b]:
		if p != null and (p.playing or p.stream != null):
			p.stream_paused = paused_state
	for arr in [_sfx_pool, _sfx_2d_pool, _loop_2d_pool]:
		for pl in arr:
			if pl != null and (pl.playing or pl.stream != null):
				pl.stream_paused = paused_state


func on_scene_changing(next_scene_path: String) -> void:
	_is_paused_ducked = false
	invalidate_spatial_cache()
	clear_transient_sfx()

	var is_menu_scene: bool = (
		next_scene_path.ends_with("main_menu.tscn")
		or next_scene_path.ends_with("level_select.tscn")
		or next_scene_path.ends_with("settings_menu.tscn")
		or next_scene_path.ends_with("credits_menu.tscn")
	)
	if is_menu_scene:
		stop_ambience(0.4 if not _background_suspended else 0.0)

	var keep_paths: Array[String] = []
	if registry != null:
		var active_entry: Dictionary = registry.get_music_entry(_current_music_state)
		var active_path: String = str(active_entry.get("path", ""))
		if not active_path.is_empty():
			keep_paths.append(active_path)
		registry.release_stream_cache(keep_paths, true)


func on_pause_opened() -> void:
	_is_paused_ducked = true
	_set_gameplay_pools_paused(true)
	if _background_suspended:
		if _active_music_player != null:
			_active_music_player.volume_db = _current_music_base_db + PAUSE_MUSIC_DUCK_DB
		return
	if _active_music_player != null and _active_music_player.playing:
		if _music_tween and _music_tween.is_running():
			_music_tween.kill()
		_music_tween = create_tween()
		_music_tween.tween_property(_active_music_player, "volume_db", _current_music_base_db + PAUSE_MUSIC_DUCK_DB, 0.2)


func on_pause_closed() -> void:
	_is_paused_ducked = false
	if _background_suspended:
		if _active_music_player != null:
			_active_music_player.volume_db = _current_music_base_db
		return
	_set_gameplay_pools_paused(false)
	if _active_music_player != null and _active_music_player.playing:
		if _music_tween and _music_tween.is_running():
			_music_tween.kill()
		_music_tween = create_tween()
		_music_tween.tween_property(_active_music_player, "volume_db", _current_music_base_db, 0.2)


func on_checkpoint_retry(level_music_state: int) -> void:
	_is_paused_ducked = false
	clear_transient_sfx()
	play_music(level_music_state, 0.5)


func on_restart_level() -> void:
	_is_paused_ducked = false
	clear_transient_sfx()


func on_game_over() -> void:
	clear_transient_sfx()
	play_music(MusicState.GAME_OVER, 0.45)


func on_level_completed() -> void:
	clear_transient_sfx()
	play_music(MusicState.LEVEL_COMPLETED, 0.5)


func on_game_completed() -> void:
	stop_all_loops()
	clear_transient_sfx([&"boss_death", &"boss_explosion"])
	play_music(MusicState.GAME_COMPLETED, 0.6)


func on_boss_phase_changed(phase_number: int) -> void:
	match phase_number:
		1:
			play_music(MusicState.BOSS_PHASE_01, 0.7)
		2:
			play_music(MusicState.BOSS_PHASE_02, 0.65)
		_:
			play_music(MusicState.BOSS_PHASE_03, 0.6)
