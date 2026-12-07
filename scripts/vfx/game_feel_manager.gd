extends Node
class_name GameFeelManager

## Markazlashtirilgan yengil Game Feel va Visual Feedback boshqaruvchisi (8.3.7).
## Yagona instansiya (autoload qo'shmasdan SceneTransition ostida) Hitstop, Camera Shake,
## Dash Ghosting (pooling) hamda zarba/o'lim/harakat zarrachalarini boshqaradi.
## Hech qanday gameplay klassi (Player, EnemyBase, OmegaXBoss) ga siklik bog'lanish yo'q.

const MAX_HITSTOP_DURATION: float = 0.065
const MAX_SHAKE_AMPLITUDE: float = 10.0
const MAX_DASH_GHOSTS: int = 12
const MAX_BURST_POOL: int = 12
const EFFECT_GROUP_NODE_NAME: String = "GameFeelEffects"

var _hitstop_end_usec: int = 0
var _hitstop_active: bool = false
var _hitstop_ticks: int = 0
var _hitstop_max_ticks: int = 2

var _shake_amplitude: float = 0.0
var _shake_duration: float = 0.0
var _shake_remaining: float = 0.0
var _shake_phase: float = 0.0
var _active_shake_offset: Vector2 = Vector2.ZERO
var _camera_override: Camera2D = null
var _last_shaken_camera: Camera2D = null

var _effects_root: Node2D = null
var _ghost_pool: Array[Sprite2D] = []
var _active_ghosts: Array[Dictionary] = []
var _burst_pool: Array[CPUParticles2D] = []
var _burst_meta: Array[float] = []
var _active_burst_count: int = 0
var _culled_offscreen_bursts: int = 0
var _is_resetting: bool = false


static func get_or_create(ctx: Node):
	if ctx == null or not is_instance_valid(ctx):
		return null
	var tree: SceneTree = ctx.get_tree()
	if tree == null or tree.root == null:
		return null

	var host_parent: Node = tree.root.get_node_or_null("SceneTransition")
	if host_parent == null:
		host_parent = tree.root
	var existing: Node = host_parent.get_node_or_null("GameFeelManager")
	if existing != null and not existing.is_queued_for_deletion() and existing.has_method("request_hitstop"):
		return existing

	var mgr: Node = new()
	mgr.name = "GameFeelManager"
	host_parent.add_child(mgr)
	return mgr


static func get_existing(ctx: Node):
	if ctx == null or not is_instance_valid(ctx):
		return null
	var tree: SceneTree = ctx.get_tree()
	if tree == null or tree.root == null:
		return null
	var host_parent: Node = tree.root.get_node_or_null("SceneTransition")
	if host_parent == null:
		host_parent = tree.root
	var existing: Node = host_parent.get_node_or_null("GameFeelManager")
	if existing != null and not existing.is_queued_for_deletion() and existing.has_method("request_hitstop"):
		return existing
	return null


static func trigger_hitstop(ctx: Node, duration: float, intensity: float = 0.92) -> void:
	var mgr = get_or_create(ctx)
	if mgr != null:
		mgr.request_hitstop(duration, intensity)


static func trigger_camera_shake(ctx: Node, amplitude: float, duration: float) -> void:
	var mgr = get_or_create(ctx)
	if mgr != null:
		mgr.request_camera_shake(amplitude, duration)


static func trigger_impact(ctx: Node, world_pos: Vector2, direction: Vector2, impact_type: StringName = &"default") -> void:
	var mgr = get_or_create(ctx)
	if mgr != null:
		mgr.play_impact(world_pos, direction, impact_type, ctx)


static func trigger_dash_feedback(ctx: Node, player_node: Node2D, sprite_node: AnimatedSprite2D = null) -> void:
	var mgr = get_or_create(ctx)
	if mgr != null:
		mgr.play_dash_feedback(player_node, sprite_node)


static func trigger_death_feedback(ctx: Node, world_pos: Vector2, enemy_type: StringName = &"patrol") -> void:
	var mgr = get_or_create(ctx)
	if mgr != null:
		mgr.play_death_feedback(world_pos, enemy_type, ctx)


static func trigger_jump_feedback(ctx: Node, foot_pos: Vector2, is_double_jump: bool = false) -> void:
	var mgr = get_or_create(ctx)
	if mgr != null:
		mgr.play_jump_feedback(foot_pos, is_double_jump, ctx)


static func trigger_footstep_dust(ctx: Node, foot_pos: Vector2, move_dir: float = 1.0) -> void:
	var mgr = get_or_create(ctx)
	if mgr != null:
		mgr.play_footstep_dust(foot_pos, move_dir, ctx)


static func clear_transient(ctx: Node) -> void:
	var mgr = get_existing(ctx)
	if mgr != null:
		mgr.clear_transient_effects()


static func reset_all(ctx: Node) -> void:
	var mgr = get_existing(ctx)
	if mgr != null:
		mgr.reset_game_feel()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100
	process_physics_priority = -100
	add_to_group(&"game_feel_managers")
	_refresh_processing_state()


func _exit_tree() -> void:
	_cancel_hitstop()
	_reset_camera_offset_immediately()
	_ghost_pool.clear()
	_active_ghosts.clear()
	_burst_pool.clear()
	_burst_meta.clear()
	_active_burst_count = 0
	_effects_root = null
	_camera_override = null
	_last_shaken_camera = null
	set_process(false)
	set_physics_process(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		on_lifecycle_interrupted()
	elif what == NOTIFICATION_UNPAUSED or what == NOTIFICATION_APPLICATION_RESUMED:
		_refresh_processing_state()


func on_lifecycle_interrupted() -> void:
	_cancel_hitstop()
	_reset_camera_offset_immediately()
	_refresh_processing_state()


func _physics_process(_delta: float) -> void:
	var tree: SceneTree = get_tree()
	var is_paused: bool = tree != null and tree.paused
	if _hitstop_active:
		if is_paused or _is_resetting:
			_cancel_hitstop()
		else:
			_hitstop_ticks += 1


func _process(delta: float) -> void:
	var tree: SceneTree = get_tree()
	var is_paused: bool = tree != null and tree.paused

	if _hitstop_active:
		if is_paused or _is_resetting:
			_cancel_hitstop()
		elif _hitstop_ticks >= 1:
			var now_usec: int = Time.get_ticks_usec()
			if _hitstop_ticks >= _hitstop_max_ticks or now_usec >= _hitstop_end_usec:
				_cancel_hitstop()

	if is_paused or _is_resetting:
		return
	if not _hitstop_active and _shake_remaining <= 0.0 and _active_ghosts.is_empty() and _active_burst_count <= 0 and _active_shake_offset.is_zero_approx():
		_refresh_processing_state()
		return

	var shake_dt: float = minf(delta / maxf(Engine.time_scale, 0.05), 0.05) if _hitstop_active else delta
	_update_camera_shake(shake_dt)
	_update_ghosts(delta)
	_update_burst_timers(delta)
	_refresh_processing_state()


func request_hitstop(duration: float, intensity: float = 0.92) -> void:
	if _is_resetting or duration <= 0.0:
		return
	var tree: SceneTree = get_tree()
	if tree == null or tree.paused:
		return

	var clamped_dur: float = clampf(duration, 0.010, MAX_HITSTOP_DURATION)
	var now_usec: int = Time.get_ticks_usec()
	var candidate_end_usec: int = now_usec + int(round(clamped_dur * 1_000_000.0))
	var max_allowed_end_usec: int = now_usec + int(round(MAX_HITSTOP_DURATION * 1_000_000.0))
	if candidate_end_usec > _hitstop_end_usec:
		_hitstop_end_usec = mini(candidate_end_usec, max_allowed_end_usec)

	var tick_hz: float = float(maxi(Engine.physics_ticks_per_second, 30))
	var req_ticks: int = clampi(int(floor(clamped_dur * tick_hz - 0.15)), 1, 3)

	var target_scale: float = clampf(1.0 - clampf(intensity, 0.0, 0.95), 0.05, 0.25)
	if not _hitstop_active:
		_hitstop_ticks = 0
		_hitstop_max_ticks = req_ticks
	else:
		_hitstop_max_ticks = maxi(_hitstop_max_ticks, req_ticks)
	if not _hitstop_active or target_scale < Engine.time_scale:
		Engine.time_scale = target_scale
	_hitstop_active = true
	_refresh_processing_state()


func request_camera_shake(amplitude: float, duration: float) -> void:
	if _is_resetting or amplitude <= 0.0 or duration <= 0.0:
		return
	var tree: SceneTree = get_tree()
	if tree == null or tree.paused:
		return
	if not _is_camera_shake_enabled():
		_reset_camera_offset_immediately()
		return

	var q_scale: float = _get_shake_quality_scale()
	if q_scale <= 0.0:
		return

	var scaled_amp: float = amplitude * q_scale
	var rem_ratio: float = (_shake_remaining / _shake_duration) if (_shake_duration > 0.001 and _shake_remaining > 0.0) else 0.0
	var current_effective: float = _shake_amplitude * rem_ratio
	_shake_amplitude = minf(MAX_SHAKE_AMPLITUDE, maxf(current_effective, scaled_amp + current_effective * 0.12))
	_shake_duration = clampf(maxf(_shake_remaining, duration), 0.05, 0.45)
	_shake_remaining = _shake_duration
	var cam: Camera2D = _resolve_active_camera()
	if cam != null:
		if _last_shaken_camera != null and _last_shaken_camera != cam and is_instance_valid(_last_shaken_camera):
			_last_shaken_camera.offset = Vector2.ZERO
		_last_shaken_camera = cam
		_apply_shake_sample(cam, 0.72)
	_refresh_processing_state()


func play_impact(world_pos: Vector2, direction: Vector2, impact_type: StringName = &"default", world_hint: Node = null) -> void:
	if _is_resetting:
		return
	if impact_type != &"boss_phase" and impact_type != &"boss_slam" and not _is_point_near_camera(world_pos):
		_culled_offscreen_bursts += 1
		return
	var quality: int = _get_visual_quality()
	var reduced_flash: bool = _is_reduced_flash()
	var parent_ctx: Node = world_hint if (world_hint != null and is_instance_valid(world_hint)) else self
	var burst: CPUParticles2D = _acquire_burst(parent_ctx)
	if burst == null:
		return

	var dir_norm: Vector2 = direction.normalized() if not direction.is_zero_approx() else Vector2.UP
	var base_count: int = 8
	var base_speed_min: float = 55.0
	var base_speed_max: float = 155.0
	var base_lifetime: float = 0.20
	var base_spread: float = 70.0
	var col := Color(0.0, 0.941176, 1.0, 0.95)
	var scale_max: float = 3.6
	var emit_dir: Vector2 = -dir_norm

	match impact_type:
		&"blade_hit":
			base_count = 14
			base_speed_min = 95.0
			base_speed_max = 225.0
			base_lifetime = 0.24
			base_spread = 85.0
			col = Color(0.15, 0.98, 1.0, 0.98)
			scale_max = 4.4
			emit_dir = dir_norm
		&"player_hurt":
			base_count = 10
			base_speed_min = 70.0
			base_speed_max = 175.0
			base_lifetime = 0.22
			base_spread = 110.0
			col = Color(1.0, 0.22, 0.35, 0.90)
			scale_max = 3.8
		&"patrol_hit":
			base_count = 8
			base_speed_min = 60.0
			base_speed_max = 160.0
			col = Color(0.75, 0.92, 1.0, 0.92)
		&"elite_hit":
			base_count = 12
			base_speed_min = 80.0
			base_speed_max = 210.0
			col = Color(1.0, 0.35, 0.65, 0.95)
			scale_max = 4.2
		&"elite_armor":
			base_count = 12
			base_speed_min = 95.0
			base_speed_max = 240.0
			base_lifetime = 0.18
			base_spread = 125.0
			col = Color(1.0, 0.85, 0.32, 0.96)
			scale_max = 4.0
		&"drone_hit":
			base_count = 10
			base_speed_min = 75.0
			base_speed_max = 185.0
			base_spread = 160.0
			col = Color(0.65, 0.45, 1.0, 0.95)
		&"turret_hit":
			base_count = 9
			base_speed_min = 70.0
			base_speed_max = 180.0
			col = Color(1.0, 0.62, 0.22, 0.95)
		&"plasma_player":
			base_count = 8
			base_speed_min = 50.0
			base_speed_max = 135.0
			base_lifetime = 0.17
			col = Color(0.0, 0.941176, 1.0, 0.95)
		&"plasma_enemy", &"boss_plasma":
			base_count = 9
			base_speed_min = 55.0
			base_speed_max = 150.0
			base_lifetime = 0.18
			col = Color(1.0, 0.25, 0.45, 0.95)
		&"boss_phase":
			base_count = 18
			base_speed_min = 90.0
			base_speed_max = 260.0
			base_lifetime = 0.32
			base_spread = 180.0
			col = Color(1.0, 0.18, 0.62, 0.95)
			scale_max = 4.8
		&"boss_slam":
			base_count = 16
			base_speed_min = 85.0
			base_speed_max = 230.0
			base_lifetime = 0.28
			base_spread = 75.0
			emit_dir = Vector2.UP
			col = Color(1.0, 0.42, 0.14, 0.95)
			scale_max = 4.8

	if reduced_flash:
		col.a = minf(col.a, 0.72)

	var count_mult: float = 0.40 if quality == 0 else (0.72 if quality == 1 else 1.0)
	var final_count: int = maxi(3 if quality > 0 else 2, int(round(float(base_count) * count_mult)))
	_start_burst(burst, world_pos, emit_dir, final_count, base_lifetime, base_spread, base_speed_min, base_speed_max, 1.8, scale_max, 180.0, col)


func play_dash_feedback(player_node: Node2D, sprite_node: AnimatedSprite2D = null) -> void:
	if _is_resetting or player_node == null or not is_instance_valid(player_node):
		return
	var quality: int = _get_visual_quality()
	if quality <= 0:
		return

	var anim_sprite: AnimatedSprite2D = sprite_node
	if anim_sprite == null:
		anim_sprite = player_node.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return

	var cur_anim: StringName = anim_sprite.animation
	if not anim_sprite.sprite_frames.has_animation(cur_anim):
		return
	var tex: Texture2D = anim_sprite.sprite_frames.get_frame_texture(cur_anim, anim_sprite.frame)
	if tex == null:
		return

	var ghost: Sprite2D = _acquire_ghost(player_node)
	if ghost == null:
		return

	var base_alpha: float = 0.42 if _is_reduced_flash() else 0.56
	ghost.texture = tex
	ghost.global_position = anim_sprite.global_position
	ghost.global_rotation = anim_sprite.global_rotation
	ghost.scale = anim_sprite.scale
	ghost.offset = anim_sprite.offset
	ghost.flip_h = anim_sprite.flip_h
	ghost.flip_v = anim_sprite.flip_v
	ghost.z_index = player_node.z_index - 1
	ghost.modulate = Color(0.0, 0.941176, 1.0, base_alpha)
	ghost.visible = true

	var life: float = 0.14 if quality == 1 else 0.18
	_active_ghosts.append({
		"sprite": ghost,
		"life": life,
		"max_life": life,
		"start_alpha": base_alpha,
	})
	_refresh_processing_state()


func play_death_feedback(world_pos: Vector2, enemy_type: StringName = &"patrol", world_hint: Node = null) -> void:
	if _is_resetting:
		return
	if enemy_type != &"boss" and not _is_point_near_camera(world_pos):
		_culled_offscreen_bursts += 1
		return
	var quality: int = _get_visual_quality()
	var parent_ctx: Node = world_hint if (world_hint != null and is_instance_valid(world_hint)) else self
	var burst: CPUParticles2D = _acquire_burst(parent_ctx)
	if burst == null:
		return

	var col := Color(1.0, 0.45, 0.22, 0.95)
	var base_count: int = 16
	var speed_max: float = 210.0
	var life: float = 0.30
	var scale_max: float = 4.8

	match enemy_type:
		&"elite":
			col = Color(1.0, 0.22, 0.55, 0.96)
			base_count = 20
			speed_max = 240.0
			life = 0.34
			scale_max = 5.2
		&"drone":
			col = Color(0.25, 0.92, 1.0, 0.95)
			base_count = 16
			speed_max = 220.0
		&"turret":
			col = Color(1.0, 0.55, 0.16, 0.95)
			base_count = 18
			speed_max = 225.0
		&"boss":
			col = Color(1.0, 0.35, 0.25, 0.98)
			base_count = 24
			speed_max = 280.0
			life = 0.38
			scale_max = 5.8

	if _is_reduced_flash():
		col.a = minf(col.a, 0.72)

	var mult: float = 0.42 if quality == 0 else (0.72 if quality == 1 else 1.0)
	var final_count: int = maxi(4 if quality > 0 else 3, int(round(float(base_count) * mult)))
	_start_burst(burst, world_pos, Vector2.UP, final_count, life, 180.0, 65.0, speed_max, 2.2, scale_max, 210.0, col)


func play_jump_feedback(foot_pos: Vector2, is_double_jump: bool = false, world_hint: Node = null) -> void:
	if _is_resetting:
		return
	var quality: int = _get_visual_quality()
	if quality <= 0 and not is_double_jump:
		return

	var parent_ctx: Node = world_hint if (world_hint != null and is_instance_valid(world_hint)) else self
	var burst: CPUParticles2D = _acquire_burst(parent_ctx)
	if burst == null:
		return

	var col: Color = Color(0.0, 0.96, 1.0, 0.88) if is_double_jump else Color(0.70, 0.92, 1.0, 0.70)
	if _is_reduced_flash():
		col.a = minf(col.a, 0.65)
	var count: int = (8 if is_double_jump else 5) if quality >= 2 else ((5 if is_double_jump else 3) if quality == 1 else 2)
	var spread: float = 135.0 if is_double_jump else 65.0
	var s_min: float = 55.0 if is_double_jump else 30.0
	var s_max: float = 135.0 if is_double_jump else 85.0
	_start_burst(burst, foot_pos, Vector2.DOWN if is_double_jump else Vector2.UP, count, 0.22, spread, s_min, s_max, 1.8, 3.6 if is_double_jump else 2.8, 110.0, col)


func play_footstep_dust(foot_pos: Vector2, move_dir: float = 1.0, world_hint: Node = null) -> void:
	if _is_resetting:
		return
	var quality: int = _get_visual_quality()
	if quality <= 0:
		return
	if not _is_point_near_camera(foot_pos):
		_culled_offscreen_bursts += 1
		return
	var parent_ctx: Node = world_hint if (world_hint != null and is_instance_valid(world_hint)) else self
	var burst: CPUParticles2D = _acquire_burst(parent_ctx)
	if burst == null:
		return

	var dir_x: float = -signf(move_dir) if not is_zero_approx(move_dir) else -1.0
	var count: int = 4 if quality >= 2 else 2
	_start_burst(burst, foot_pos, Vector2(dir_x, -0.45).normalized(), count, 0.16, 35.0, 22.0, 58.0, 1.5, 2.6, 80.0, Color(0.62, 0.86, 0.98, 0.55))


func clear_transient_effects() -> void:
	_cancel_hitstop()
	_reset_camera_offset_immediately()
	for entry in _active_ghosts:
		var sp: Variant = entry.get("sprite")
		if is_instance_valid(sp) and sp is Sprite2D:
			(sp as Sprite2D).visible = false
	_active_ghosts.clear()
	for sp_pool in _ghost_pool:
		if is_instance_valid(sp_pool):
			sp_pool.visible = false
	for i in range(_burst_pool.size()):
		var bp: CPUParticles2D = _burst_pool[i]
		if is_instance_valid(bp):
			bp.emitting = false
			bp.visible = false
		_burst_meta[i] = 0.0
	_active_burst_count = 0
	_refresh_processing_state()


func reset_game_feel() -> void:
	_is_resetting = true
	clear_transient_effects()
	_camera_override = null
	_last_shaken_camera = null
	if _effects_root != null and is_instance_valid(_effects_root):
		_effects_root.queue_free()
	_effects_root = null
	_ghost_pool.clear()
	_burst_pool.clear()
	_burst_meta.clear()
	_active_burst_count = 0
	_is_resetting = false
	_refresh_processing_state()


func is_hitstop_active() -> bool:
	return _hitstop_active


func get_active_shake_offset() -> Vector2:
	return _active_shake_offset


func get_active_ghost_count() -> int:
	return _active_ghosts.size()


func get_active_burst_count() -> int:
	return _active_burst_count


func get_pool_stats() -> Dictionary:
	return {
		"ghost_pool": _ghost_pool.size(),
		"active_ghosts": _active_ghosts.size(),
		"burst_pool": _burst_pool.size(),
		"active_bursts": _active_burst_count,
		"culled_offscreen_bursts": _culled_offscreen_bursts,
	}


func set_camera_override(cam: Camera2D) -> void:
	if _camera_override != cam and _last_shaken_camera != null and is_instance_valid(_last_shaken_camera):
		_last_shaken_camera.offset = Vector2.ZERO
	_camera_override = cam


func _cancel_hitstop() -> void:
	_hitstop_end_usec = 0
	_hitstop_active = false
	_hitstop_ticks = 0
	_hitstop_max_ticks = 2
	if not is_equal_approx(Engine.time_scale, 1.0):
		Engine.time_scale = 1.0
	if not _is_resetting:
		_refresh_processing_state()


func _update_camera_shake(delta: float) -> void:
	if _shake_remaining <= 0.0:
		if not _active_shake_offset.is_zero_approx():
			_reset_camera_offset_immediately()
		return

	if not _is_camera_shake_enabled():
		_reset_camera_offset_immediately()
		return

	var cam: Camera2D = _resolve_active_camera()
	if cam == null:
		_shake_remaining = 0.0
		_active_shake_offset = Vector2.ZERO
		return

	if _last_shaken_camera != null and _last_shaken_camera != cam and is_instance_valid(_last_shaken_camera):
		_last_shaken_camera.offset = Vector2.ZERO
	_last_shaken_camera = cam

	var step_dt: float = clampf(delta, 0.0, 0.035)
	_shake_remaining = maxf(0.0, _shake_remaining - step_dt)
	if _shake_remaining <= 0.0:
		_shake_amplitude = 0.0
		_shake_duration = 0.0
		_active_shake_offset = Vector2.ZERO
		cam.offset = Vector2.ZERO
		return

	_apply_shake_sample(cam, step_dt * 52.0)


func _apply_shake_sample(cam: Camera2D, phase_step: float) -> void:
	var t: float = _shake_remaining / maxf(_shake_duration, 0.001)
	var current_amp: float = _shake_amplitude * t * t
	_shake_phase += phase_step
	var ox: float = sin(_shake_phase * 1.13) * 0.72 + cos(_shake_phase * 2.41) * 0.28
	var oy: float = cos(_shake_phase * 1.37) * 0.72 + sin(_shake_phase * 2.19) * 0.28
	_active_shake_offset = Vector2(ox, oy).limit_length(1.0) * current_amp
	cam.offset = _active_shake_offset


func _reset_camera_offset_immediately() -> void:
	_shake_remaining = 0.0
	_shake_amplitude = 0.0
	_shake_duration = 0.0
	_active_shake_offset = Vector2.ZERO
	if _last_shaken_camera != null and is_instance_valid(_last_shaken_camera):
		_last_shaken_camera.offset = Vector2.ZERO
	var cam: Camera2D = _resolve_active_camera()
	if cam != null and is_instance_valid(cam):
		cam.offset = Vector2.ZERO


func _resolve_active_camera() -> Camera2D:
	if _camera_override != null and is_instance_valid(_camera_override):
		return _camera_override
	if not is_inside_tree():
		return null
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var vp: Viewport = tree.root
	if vp != null:
		var cam: Camera2D = vp.get_camera_2d()
		if cam != null and is_instance_valid(cam):
			return cam
	var players: Array[Node] = tree.get_nodes_in_group(&"player")
	for p in players:
		if p != null and is_instance_valid(p):
			var c: Node = p.get_node_or_null("Camera2D")
			if c is Camera2D:
				return c as Camera2D
	return null


func _update_ghosts(delta: float) -> void:
	if _active_ghosts.is_empty():
		return
	var write_idx: int = 0
	for i in range(_active_ghosts.size()):
		var g: Dictionary = _active_ghosts[i]
		var sp: Variant = g.get("sprite")
		if not is_instance_valid(sp) or not (sp is Sprite2D):
			continue
		var life: float = float(g["life"]) - delta
		if life <= 0.0:
			(sp as Sprite2D).visible = false
			continue
		g["life"] = life
		var frac: float = clampf(life / maxf(float(g["max_life"]), 0.001), 0.0, 1.0)
		(sp as Sprite2D).modulate.a = float(g["start_alpha"]) * frac
		_active_ghosts[write_idx] = g
		write_idx += 1
	_active_ghosts.resize(write_idx)


func _update_burst_timers(delta: float) -> void:
	if _active_burst_count <= 0:
		return
	var active_left: int = 0
	for i in range(_burst_meta.size()):
		if _burst_meta[i] > 0.0:
			_burst_meta[i] = maxf(0.0, _burst_meta[i] - delta)
			if _burst_meta[i] <= 0.0:
				if i < _burst_pool.size() and is_instance_valid(_burst_pool[i]):
					_burst_pool[i].emitting = false
					_burst_pool[i].visible = false
			else:
				active_left += 1
	_active_burst_count = active_left


func _refresh_processing_state() -> void:
	var tree: SceneTree = get_tree() if is_inside_tree() else null
	var is_paused: bool = tree != null and tree.paused
	var need_process: bool = not is_paused and (_hitstop_active or _shake_remaining > 0.0 or not _active_ghosts.is_empty() or _active_burst_count > 0)
	var need_physics: bool = not is_paused and _hitstop_active
	if is_processing() != need_process:
		set_process(need_process)
	if is_physics_processing() != need_physics:
		set_physics_process(need_physics)


func _is_point_near_camera(world_pos: Vector2, margin: float = 220.0) -> bool:
	var cam: Camera2D = _resolve_active_camera()
	if cam == null or not is_instance_valid(cam):
		return true
	var vp: Viewport = cam.get_viewport()
	if vp == null:
		return true
	var view_size: Vector2 = vp.get_visible_rect().size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		return true
	var zoom_vec: Vector2 = cam.zoom
	var half_w: float = (view_size.x * 0.5) / maxf(zoom_vec.x, 0.1) + margin
	var half_h: float = (view_size.y * 0.5) / maxf(zoom_vec.y, 0.1) + margin
	var center: Vector2 = cam.get_screen_center_position()
	if center.is_zero_approx():
		center = cam.global_position
	return absf(world_pos.x - center.x) <= half_w and absf(world_pos.y - center.y) <= half_h


func _ensure_effects_root(world_hint: Node) -> Node2D:
	var target_parent: Node = _resolve_world_parent(world_hint)
	if target_parent == null:
		return null

	if _effects_root != null and is_instance_valid(_effects_root):
		if _effects_root.get_parent() == target_parent and not _effects_root.is_queued_for_deletion():
			return _effects_root
		_effects_root.queue_free()

	_effects_root = null
	_ghost_pool.clear()
	_active_ghosts.clear()
	_burst_pool.clear()
	_burst_meta.clear()

	var existing_root: Node = target_parent.get_node_or_null(EFFECT_GROUP_NODE_NAME)
	if is_instance_valid(existing_root) and existing_root is Node2D and not existing_root.is_queued_for_deletion():
		_effects_root = existing_root as Node2D
		return _effects_root

	_effects_root = Node2D.new()
	_effects_root.name = EFFECT_GROUP_NODE_NAME
	_effects_root.z_index = 18
	_effects_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	target_parent.add_child(_effects_root)
	return _effects_root


func _resolve_world_parent(world_hint: Node) -> Node:
	var tree: SceneTree = get_tree()
	if tree == null or tree.root == null:
		return null
	if world_hint != null and is_instance_valid(world_hint) and not world_hint.is_queued_for_deletion():
		var cur: Node = world_hint
		while cur != null and cur.get_parent() != null and cur.get_parent() != tree.root:
			cur = cur.get_parent()
		if cur != null and cur.get_parent() == tree.root and not cur.is_queued_for_deletion() and cur != self and not cur.name.begins_with("SceneTransition") and not cur.name.begins_with("AudioManager"):
			return cur
	if tree.current_scene != null and is_instance_valid(tree.current_scene) and not tree.current_scene.is_queued_for_deletion():
		return tree.current_scene
	for c in tree.root.get_children():
		if not (c.name in ["SettingsManager", "AudioManager", "SceneTransition", "LevelProgressManager", "MobileInputManager"]) and not c.is_queued_for_deletion():
			return c
	return null


func _acquire_ghost(world_hint: Node) -> Sprite2D:
	var root_2d: Node2D = _ensure_effects_root(world_hint)
	if root_2d == null:
		return null

	for sp in _ghost_pool:
		if is_instance_valid(sp) and not sp.visible:
			return sp

	if _ghost_pool.size() < MAX_DASH_GHOSTS:
		var sp_new := Sprite2D.new()
		sp_new.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp_new.visible = false
		root_2d.add_child(sp_new)
		_ghost_pool.append(sp_new)
		return sp_new

	if not _active_ghosts.is_empty():
		var oldest: Dictionary = _active_ghosts.pop_front()
		var sp_old: Variant = oldest.get("sprite")
		if is_instance_valid(sp_old) and sp_old is Sprite2D:
			return sp_old as Sprite2D
	return null


func _acquire_burst(world_hint: Node) -> CPUParticles2D:
	var root_2d: Node2D = _ensure_effects_root(world_hint)
	if root_2d == null:
		return null

	for i in range(_burst_pool.size()):
		if is_instance_valid(_burst_pool[i]) and _burst_meta[i] <= 0.0:
			return _burst_pool[i]

	if _burst_pool.size() < MAX_BURST_POOL:
		var p := CPUParticles2D.new()
		p.emitting = false
		p.visible = false
		p.one_shot = true
		p.explosiveness = 0.95
		p.local_coords = false
		root_2d.add_child(p)
		_burst_pool.append(p)
		_burst_meta.append(0.0)
		return p

	var min_idx: int = 0
	var min_rem: float = _burst_meta[0]
	for i in range(1, _burst_meta.size()):
		if _burst_meta[i] < min_rem:
			min_rem = _burst_meta[i]
			min_idx = i
	return _burst_pool[min_idx] if is_instance_valid(_burst_pool[min_idx]) else null


func _start_burst(
	p: CPUParticles2D,
	world_pos: Vector2,
	emit_dir: Vector2,
	count: int,
	lifetime_sec: float,
	spread_deg: float,
	speed_min: float,
	speed_max: float,
	scale_min: float,
	scale_max: float,
	gravity_y: float,
	col: Color
) -> void:
	var idx: int = _burst_pool.find(p)
	p.global_position = world_pos
	p.amount = maxi(1, count)
	p.lifetime = lifetime_sec
	p.direction = emit_dir.normalized() if not emit_dir.is_zero_approx() else Vector2.UP
	p.spread = spread_deg
	p.gravity = Vector2(0.0, gravity_y)
	p.initial_velocity_min = speed_min
	p.initial_velocity_max = speed_max
	p.scale_amount_min = scale_min
	p.scale_amount_max = scale_max
	p.color = col
	p.visible = true
	p.restart()
	if idx != -1:
		if _burst_meta[idx] <= 0.0:
			_active_burst_count += 1
		_burst_meta[idx] = lifetime_sec + 0.05
	_refresh_processing_state()


func _get_visual_quality() -> int:
	var sm: Node = get_node_or_null("/root/SettingsManager")
	if sm != null:
		return clampi(int(sm.get("visual_effects")), 0, 2)
	return 2


func _get_shake_quality_scale() -> float:
	var q: int = _get_visual_quality()
	if q <= 0:
		return 0.45
	if q == 1:
		return 0.78
	return 1.0


func _is_camera_shake_enabled() -> bool:
	var sm: Node = get_node_or_null("/root/SettingsManager")
	if sm != null and "camera_shake_enabled" in sm:
		return bool(sm.get("camera_shake_enabled"))
	return true


func _is_reduced_flash() -> bool:
	var sm: Node = get_node_or_null("/root/SettingsManager")
	if sm != null and "reduced_flash" in sm:
		return bool(sm.get("reduced_flash"))
	return false
