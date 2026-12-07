extends CharacterBody2D
class_name EnemyBase

## Barcha dushmanlar uchun umumiy baza klassi.
## State Machine, Health, Line-of-Sight (devor ortidan ko'rmaslik), Hit Flash va Score Reward ni boshqaradi.

signal enemy_died(enemy: EnemyBase, score_reward: int)

enum State {
	IDLE = 0,
	PATROL = 1,
	CHASE = 2,
	ATTACK = 3,
	HURT = 4,
	DEAD = 5,
	ALERT = 6,
	SEARCH = 7,
	RETURN = 8,
	ATTACK_WINDUP = 9,
	RECOVERY = 10,
}

enum AITier {
	ACTIVE = 0,
	WARM = 1,
	DISTANT = 2,
}

const AI_ACTIVE_ENTER_SQ: float = 820.0 * 820.0
const AI_ACTIVE_EXIT_SQ: float = 940.0 * 940.0
const AI_WARM_ENTER_SQ: float = 1500.0 * 1500.0
const AI_WARM_EXIT_SQ: float = 1650.0 * 1650.0

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/weapons/projectile.tscn")

@export_group("Asosiy Parametrlar")
@export var damage: int = 15
@export var score_reward: int = 100
@export var detection_range: float = 340.0
@export var attack_range: float = 48.0
@export var attack_cooldown: float = 1.1

@export_group("AI Ko'rish va Xotira (8.3.4)")
@export var use_directional_fov: bool = false
@export_range(10.0, 360.0) var fov_degrees: float = 360.0
@export var rear_awareness_radius: float = 0.0
@export var detection_memory_duration: float = 0.0
@export var search_duration: float = 1.4
@export var max_chase_distance: float = 680.0
@export var detection_interval: float = 0.08
@export var use_offscreen_guard: bool = false
@export var vertical_activation_margin: float = 280.0

@onready var health_component: HealthComponent = $HealthComponent
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var los_ray: RayCast2D = $LineOfSightRay
@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer

var current_state: State = State.PATROL
var _player_ref: Player = null
var _facing_dir: int = 1
var _flash_tween: Tween
var _footstep_timer: float = 0.0
var _prev_global_x: float = 0.0
var _move_streak: float = 0.0
var _was_chasing: bool = false

var _spawn_origin: Vector2 = Vector2.ZERO
var _spawn_facing_dir: int = 1
var _ai_serial: int = 0
var _last_known_player_pos: Vector2 = Vector2.ZERO
var _has_last_known_pos: bool = false
var _memory_timer: float = 0.0
var _search_timer: float = 0.0
var _aggro_memory_timer: float = 0.0
var _los_cache_timer: float = 0.0
var _los_cached_visible: bool = false
var _player_lookup_cooldown: float = 0.0
var _ai_tier: int = AITier.ACTIVE
var _ai_tick_counter: int = 0
var _ai_stagger_slot: int = 0
var _ai_accum_delta: float = 0.0
var _step_delta: float = 0.0
var _wake_lock_timer: float = 0.0
var _cached_vp: Viewport = null
var _cached_cam: Camera2D = null
var _los_eval_frame: int = -1
var _los_eval_enemy_pos: Vector2 = Vector2(INF, INF)
var _los_eval_player_pos: Vector2 = Vector2(INF, INF)
var _los_eval_result: bool = false


func _ready() -> void:
	add_to_group(&"enemies")
	_ai_stagger_slot = int(abs(get_instance_id()))
	_spawn_origin = global_position
	_spawn_facing_dir = _facing_dir
	_prev_global_x = global_position.x
	attack_cooldown_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	attack_cooldown_timer.wait_time = attack_cooldown
	los_ray.enabled = false
	los_ray.collision_mask = 1
	los_ray.exclude_parent = true
	los_ray.hit_from_inside = false
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)
	_find_player()


func _is_boss_summoned_unit() -> bool:
	return false


func _should_step_ai(delta: float, settled: bool = true) -> bool:
	_ai_tick_counter += 1
	_ai_accum_delta += delta
	if _wake_lock_timer > 0.0:
		_wake_lock_timer = maxf(0.0, _wake_lock_timer - delta)

	var force_active: bool = (
		_is_boss_summoned_unit()
		or _wake_lock_timer > 0.0
		or current_state in [State.ALERT, State.CHASE, State.SEARCH, State.ATTACK_WINDUP, State.ATTACK, State.RECOVERY, State.RETURN, State.HURT]
		or not settled
	)
	if force_active:
		_ai_tier = AITier.ACTIVE
		_step_delta = _ai_accum_delta
		_ai_accum_delta = 0.0
		return true

	# Tez o'tkazib yuborish: WARM (har 3-tick) va DISTANT (har 12-tick) bo'sh kadrlarda masofa hisoblanmaydi
	if _ai_tier != AITier.ACTIVE:
		var stride_fast: int = 3 if _ai_tier == AITier.WARM else 12
		if ((_ai_tick_counter + _ai_stagger_slot) % stride_fast) != 0:
			return false

	if not _ensure_player_ref(delta):
		_ai_tier = AITier.ACTIVE
		_step_delta = _ai_accum_delta
		_ai_accum_delta = 0.0
		return true

	var d2: float = global_position.distance_squared_to(_player_ref.global_position)
	match _ai_tier:
		AITier.ACTIVE:
			if d2 > AI_ACTIVE_EXIT_SQ:
				_ai_tier = AITier.WARM if d2 <= AI_WARM_EXIT_SQ else AITier.DISTANT
		AITier.WARM:
			if d2 <= AI_ACTIVE_ENTER_SQ:
				_ai_tier = AITier.ACTIVE
			elif d2 > AI_WARM_EXIT_SQ:
				_ai_tier = AITier.DISTANT
		AITier.DISTANT:
			if d2 <= AI_ACTIVE_ENTER_SQ:
				_ai_tier = AITier.ACTIVE
			elif d2 <= AI_WARM_ENTER_SQ:
				_ai_tier = AITier.WARM

	if _ai_tier != AITier.ACTIVE:
		var stride: int = 3 if _ai_tier == AITier.WARM else 12
		if ((_ai_tick_counter + _ai_stagger_slot) % stride) != 0:
			return false

	_step_delta = _ai_accum_delta
	_ai_accum_delta = 0.0
	if _ai_tier == AITier.DISTANT:
		_step_delta = minf(_step_delta, 0.05)
	return true


func _find_player() -> void:
	if _player_ref != null and is_instance_valid(_player_ref):
		return
	var players: Array[Node] = get_tree().get_nodes_in_group(&"player")
	if not players.is_empty() and players[0] is Player:
		_player_ref = players[0] as Player


func _ensure_player_ref(delta: float = 0.0) -> bool:
	if _player_ref != null and is_instance_valid(_player_ref):
		return not _player_ref.health_component.is_dead()
	_player_ref = null
	_player_lookup_cooldown -= delta
	if _player_lookup_cooldown <= 0.0:
		_player_lookup_cooldown = 0.25
		_find_player()
	return _player_ref != null and is_instance_valid(_player_ref) and not _player_ref.health_component.is_dead()


func _tick_shared_timers(delta: float) -> void:
	if _memory_timer > 0.0:
		_memory_timer = maxf(0.0, _memory_timer - delta)
	if _aggro_memory_timer > 0.0:
		_aggro_memory_timer = maxf(0.0, _aggro_memory_timer - delta)
	if _los_cache_timer > 0.0:
		_los_cache_timer = maxf(0.0, _los_cache_timer - delta)


func take_damage(amount: int, knockback_dir: Vector2 = Vector2.ZERO) -> bool:
	if current_state == State.DEAD:
		return false
	return health_component.take_damage(amount, knockback_dir)


func _get_player_target_point() -> Vector2:
	if _player_ref != null and is_instance_valid(_player_ref):
		return _player_ref.global_position
	return global_position


func _has_clear_los_now() -> bool:
	if _player_ref == null or not is_instance_valid(_player_ref) or _player_ref.health_component.is_dead():
		return false
	var target_pt: Vector2 = _get_player_target_point()
	var cur_frame: int = Engine.get_physics_frames()
	if (
		_los_eval_frame == cur_frame
		and _los_eval_enemy_pos.is_equal_approx(global_position)
		and _los_eval_player_pos.is_equal_approx(target_pt)
	):
		return _los_eval_result
	los_ray.target_position = los_ray.to_local(target_pt)
	los_ray.force_raycast_update()
	_los_eval_frame = cur_frame
	_los_eval_enemy_pos = global_position
	_los_eval_player_pos = target_pt
	_los_eval_result = not los_ray.is_colliding()
	return _los_eval_result


func _is_within_camera_fairness(was_engaged: bool) -> bool:
	if not use_offscreen_guard or _player_ref == null or not is_instance_valid(_player_ref):
		return true

	var enemy_pos: Vector2 = los_ray.global_position if los_ray != null else global_position
	var v_margin: float = vertical_activation_margin + (40.0 if was_engaged else 0.0)
	if absf(enemy_pos.y - _player_ref.global_position.y) > v_margin:
		return false

	if _cached_vp == null or not is_instance_valid(_cached_vp):
		_cached_vp = get_viewport()
	if _cached_vp == null:
		return true
	var vis_size: Vector2 = _cached_vp.get_visible_rect().size
	if vis_size.x <= 0.0 or vis_size.y <= 0.0:
		return true

	if _cached_cam == null or not is_instance_valid(_cached_cam):
		_cached_cam = _cached_vp.get_camera_2d()
		if _cached_cam == null and _player_ref.camera != null:
			_cached_cam = _player_ref.camera
	var zoom_vec: Vector2 = _cached_cam.zoom if _cached_cam != null and not _cached_cam.zoom.is_zero_approx() else Vector2.ONE
	var world_size: Vector2 = Vector2(vis_size.x / zoom_vec.x, vis_size.y / zoom_vec.y)
	var cam_center: Vector2 = _cached_cam.get_screen_center_position() if _cached_cam != null else _player_ref.global_position
	var screen_rect := Rect2(cam_center - world_size * 0.5, world_size)
	var pad: float = 36.0 if was_engaged else -8.0
	return screen_rect.grow(pad).has_point(enemy_pos)


func _is_engaged_state() -> bool:
	return current_state in [State.ALERT, State.CHASE, State.SEARCH, State.ATTACK_WINDUP, State.ATTACK, State.RECOVERY]


func _passes_vision_cone(to_player: Vector2, dist: float) -> bool:
	if not use_directional_fov:
		return true
	if dist <= rear_awareness_radius:
		return true
	if _aggro_memory_timer > 0.0 or current_state in [State.ALERT, State.CHASE, State.ATTACK_WINDUP, State.ATTACK]:
		return true
	if is_zero_approx(to_player.length_squared()):
		return true
	var forward := Vector2(float(_facing_dir), 0.0)
	var cos_half_fov: float = cos(deg_to_rad(fov_degrees * 0.5))
	return to_player.normalized().dot(forward) >= cos_half_fov


func _can_see_player(force_los_refresh: bool = false) -> bool:
	if not _ensure_player_ref(0.0):
		_los_cached_visible = false
		return false

	var to_player: Vector2 = _get_player_target_point() - global_position
	var dist_sq: float = to_player.length_squared()
	if dist_sq > detection_range * detection_range:
		_los_cached_visible = false
		return false

	var dist: float = sqrt(dist_sq)
	var engaged: bool = _is_engaged_state() or _aggro_memory_timer > 0.0
	if not _is_within_camera_fairness(engaged):
		_los_cached_visible = false
		return false

	if not _passes_vision_cone(to_player, dist):
		_los_cached_visible = false
		return false

	if force_los_refresh or _los_cache_timer <= 0.0 or engaged:
		_los_cached_visible = _has_clear_los_now()
		_los_cache_timer = maxf(detection_interval, 0.02)

	if _los_cached_visible:
		_last_known_player_pos = _player_ref.global_position
		_has_last_known_pos = true
		_memory_timer = detection_memory_duration

	return _los_cached_visible


func _can_attack_player_with_los() -> bool:
	if not _ensure_player_ref(0.0):
		return false
	var max_atk: float = attack_range + 8.0
	if global_position.distance_squared_to(_player_ref.global_position) > max_atk * max_atk:
		return false
	return _has_clear_los_now()


func _distance_to_player() -> float:
	if _player_ref == null or not is_instance_valid(_player_ref):
		return INF
	return global_position.distance_to(_player_ref.global_position)


func _face_direction(dir: int) -> void:
	_facing_dir = 1 if dir >= 0 else -1
	if animated_sprite != null:
		animated_sprite.flip_h = _facing_dir < 0


func _spawn_enemy_projectile(origin: Vector2, direction: Vector2, speed: float) -> void:
	var proj := PROJECTILE_SCENE.instantiate() as Projectile
	var parent_node: Node = get_tree().current_scene
	if parent_node == null:
		parent_node = get_tree().root
	parent_node.add_child(proj)
	proj.launch(origin, direction, speed, damage, true, self, false)


func _on_damaged(_amount: int, knockback_dir: Vector2) -> void:
	if current_state == State.DEAD:
		return
	var reduced_flash: bool = has_node("/root/SettingsManager") and SettingsManager.reduced_flash
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
	animated_sprite.modulate = Color(1.45, 0.55, 0.62, 1.0) if reduced_flash else Color(2.0, 0.35, 0.45, 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.14)
	GameFeel.trigger_impact(self, _get_vfx_center(), knockback_dir, _get_hit_impact_type())

	_aggro_memory_timer = maxf(_aggro_memory_timer, 1.6)
	_los_cache_timer = 0.0
	_los_eval_frame = -1
	_ai_tier = AITier.ACTIVE
	_wake_lock_timer = 1.5
	_ai_accum_delta = 0.0
	if _player_ref != null and is_instance_valid(_player_ref) and not _player_ref.health_component.is_dead():
		var src_dir: int = 1 if _player_ref.global_position.x >= global_position.x else -1
		if not is_zero_approx(knockback_dir.x):
			src_dir = -1 if knockback_dir.x > 0.0 else 1
		if use_directional_fov and current_state in [State.PATROL, State.IDLE, State.RETURN, State.SEARCH]:
			_face_direction(src_dir)
		_memory_timer = maxf(_memory_timer, detection_memory_duration)
		_search_timer = maxf(_search_timer, search_duration)
		if _has_clear_los_now():
			_last_known_player_pos = _player_ref.global_position
		else:
			_last_known_player_pos = global_position + Vector2(float(src_dir) * 96.0, 0.0)
		_has_last_known_pos = true


func _on_died() -> void:
	if current_state == State.DEAD:
		return
	_ai_serial += 1
	current_state = State.DEAD
	set_physics_process(false)
	attack_cooldown_timer.stop()
	collision_shape.set_deferred("disabled", true)
	velocity = Vector2.ZERO
	_was_chasing = false
	GameFeel.trigger_death_feedback(self, _get_vfx_center(), _get_death_vfx_type())
	GameFeel.trigger_hitstop(self, 0.030, 0.92)
	GameFeel.trigger_camera_shake(self, 2.5, 0.10)
	enemy_died.emit(self, score_reward)


func _get_vfx_center() -> Vector2:
	if collision_shape != null and is_instance_valid(collision_shape):
		return collision_shape.global_position
	return global_position


func _get_hit_impact_type() -> StringName:
	return &"patrol_hit"


func _get_death_vfx_type() -> StringName:
	return &"patrol"


func reset_to_checkpoint_state() -> void:
	if current_state == State.DEAD or health_component.is_dead():
		return
	_ai_serial += 1
	attack_cooldown_timer.stop()
	velocity = Vector2.ZERO
	global_position = _spawn_origin
	_face_direction(_spawn_facing_dir)
	_memory_timer = 0.0
	_aggro_memory_timer = 0.0
	_search_timer = 0.0
	_has_last_known_pos = false
	_last_known_player_pos = Vector2.ZERO
	_los_cache_timer = 0.0
	_los_eval_frame = -1
	_ai_tier = AITier.ACTIVE
	_wake_lock_timer = 0.0
	_ai_accum_delta = 0.0
	_los_cached_visible = false
	_was_chasing = false
	_move_streak = 0.0
	_footstep_timer = 0.0
	_prev_global_x = global_position.x
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
	animated_sprite.modulate = Color.WHITE
	collision_shape.set_deferred("disabled", false)
	health_component.reset_health()
	set_physics_process(true)


func _play_sfx_at(sound_id: StringName, world_pos: Vector2 = global_position) -> bool:
	if has_node("/root/AudioManager"):
		return AudioManager.play_sfx_at(sound_id, world_pos)
	return false


func _update_ground_footstep(delta: float, allow_move: bool, sound_id: StringName, cadence: float) -> void:
	if allow_move and is_on_floor() and absf(velocity.x) >= 18.0:
		var moved_speed_x: float = absf(global_position.x - _prev_global_x) / maxf(delta, 0.0001)
		if absf(get_real_velocity().x) >= 18.0 and moved_speed_x >= 18.0:
			_move_streak += delta
			if _move_streak >= 0.06:
				_footstep_timer -= delta
				if _footstep_timer <= 0.0:
					_play_sfx_at(sound_id, global_position)
					_footstep_timer = cadence
			return
	_move_streak = 0.0
	_footstep_timer = minf(_footstep_timer, 0.08)


func _update_chase_alert(sound_id: StringName) -> void:
	if current_state in [State.ALERT, State.CHASE]:
		if not _was_chasing:
			_was_chasing = true
			_play_sfx_at(sound_id, global_position)
	elif current_state in [State.PATROL, State.IDLE, State.RETURN, State.DEAD]:
		_was_chasing = false
