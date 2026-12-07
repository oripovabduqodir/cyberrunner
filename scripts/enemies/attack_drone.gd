extends EnemyBase
class_name AttackDrone

## Havoda patrul qiluvchi, ogohlantiruvchi va energiya snaryadini otuvchi dron.

@export_group("Attack Drone")
@export var patrol_speed: float = 95.0
@export var patrol_distance: float = 160.0
@export var projectile_speed: float = 360.0
@export var warning_duration: float = 0.42
@export var optimal_min_range: float = 180.0
@export var optimal_max_range: float = 260.0
@export var is_boss_summoned: bool = false

@onready var muzzle: Marker2D = $Muzzle

var _origin_pos: Vector2
var _bob_time: float = 0.0
var _is_warning: bool = false
var _engine_loop_token: StringName = &""
var _engine_loop_active: bool = false
var _return_timer: float = 0.0


func _init() -> void:
	use_directional_fov = false
	use_offscreen_guard = true
	vertical_activation_margin = 280.0
	detection_memory_duration = 1.4
	max_chase_distance = 680.0


func _ready() -> void:
	super._ready()
	_origin_pos = _spawn_origin
	_engine_loop_token = StringName("drone_%d" % get_instance_id())
	animated_sprite.animation_finished.connect(_on_animation_finished)


func configure_boss_summoned() -> void:
	is_boss_summoned = true
	use_offscreen_guard = false
	detection_range = 900.0
	max_chase_distance = 1200.0
	_ai_tier = AITier.ACTIVE
	add_to_group(&"boss_summoned_drones")


func _is_boss_summoned_unit() -> bool:
	return is_boss_summoned


func disarm_for_encounter_cleanup() -> void:
	_ai_serial += 1
	current_state = State.DEAD
	_is_warning = false
	_was_chasing = false
	attack_cooldown_timer.stop()
	_stop_engine_loop()
	velocity = Vector2.ZERO
	collision_shape.set_deferred("disabled", true)
	queue_free()


func _exit_tree() -> void:
	_stop_engine_loop()


func reset_to_checkpoint_state() -> void:
	_stop_engine_loop()
	super.reset_to_checkpoint_state()
	if current_state == State.DEAD:
		return
	_is_warning = false
	_return_timer = 0.0
	_origin_pos = _spawn_origin
	current_state = State.PATROL
	animated_sprite.play(&"hover")


func _physics_process(delta: float) -> void:
	if current_state == State.DEAD:
		_stop_engine_loop()
		return

	if not _should_step_ai(delta, true):
		return

	var step_delta: float = _step_delta
	var tier: int = _ai_tier
	_tick_shared_timers(step_delta)
	_bob_time += step_delta * 2.6

	if tier == AITier.DISTANT and not _is_warning and current_state in [State.PATROL, State.IDLE]:
		_stop_engine_loop()
		if not _can_see_player():
			velocity = Vector2.ZERO
			return

	_update_engine_loop()

	if _is_warning:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if current_state == State.RETURN:
		_process_return(step_delta)
	elif _can_see_player():
		if global_position.distance_squared_to(_spawn_origin) > max_chase_distance * max_chase_distance and _player_ref.global_position.distance_squared_to(global_position) > (detection_range * 0.85) * (detection_range * 0.85):
			current_state = State.RETURN
			_return_timer = 4.0
		else:
			current_state = State.CHASE
			_update_chase_alert(&"drone_alert")
			var dir_vec: Vector2 = _player_ref.global_position - global_position
			_face_direction(1 if dir_vec.x >= 0.0 else -1)

			var dist_sq: float = dir_vec.length_squared()
			var dist: float = sqrt(dist_sq)
			if dist <= attack_range and attack_cooldown_timer.is_stopped() and _has_clear_los_now():
				_begin_attack_warning()
				return

			if dist > optimal_max_range + 12.0:
				velocity = dir_vec.normalized() * patrol_speed
			elif dist < optimal_min_range - 12.0 and dist > 1.0:
				var retreat_dir: Vector2 = -dir_vec.normalized()
				velocity = retreat_dir * (patrol_speed * 0.85) + Vector2(0.0, sin(_bob_time) * 16.0)
			else:
				velocity = Vector2(0.0, sin(_bob_time) * 28.0)
	else:
		if global_position.distance_squared_to(_spawn_origin) > (patrol_distance * 1.4) * (patrol_distance * 1.4):
			current_state = State.RETURN
			_return_timer = 4.0
		else:
			current_state = State.PATROL
			_update_chase_alert(&"drone_alert")
			var offset_x: float = global_position.x - _origin_pos.x
			if offset_x > patrol_distance:
				_face_direction(-1)
			elif offset_x < -patrol_distance:
				_face_direction(1)

			velocity.x = _facing_dir * patrol_speed
			velocity.y = sin(_bob_time) * 32.0

	move_and_slide()
	if is_on_wall() and current_state == State.PATROL:
		_face_direction(-_facing_dir)
	if animated_sprite.animation != &"hover":
		animated_sprite.play(&"hover")


func _process_return(delta: float) -> void:
	if _can_see_player() and global_position.distance_to(_spawn_origin) < max_chase_distance * 0.85:
		current_state = State.CHASE
		return
	_return_timer -= delta
	var to_home: Vector2 = _spawn_origin - global_position
	if to_home.length() <= 24.0 or _return_timer <= 0.0:
		velocity = Vector2.ZERO
		current_state = State.PATROL
		return
	_face_direction(1 if to_home.x >= 0.0 else -1)
	velocity = to_home.normalized() * patrol_speed
	move_and_slide()
	if is_on_wall():
		velocity = Vector2.ZERO
		current_state = State.PATROL


func _begin_attack_warning() -> void:
	if current_state == State.DEAD:
		return
	var expected_serial: int = _ai_serial
	current_state = State.ATTACK_WINDUP
	_is_warning = true
	attack_cooldown_timer.start(attack_cooldown)
	animated_sprite.play(&"warn")

	var tree: SceneTree = get_tree()
	if tree == null:
		return
	await tree.create_timer(warning_duration, false).timeout
	if expected_serial != _ai_serial or current_state != State.ATTACK_WINDUP or not is_instance_valid(self):
		return

	if _ensure_player_ref(0.0) and _can_attack_player_with_los():
		current_state = State.ATTACK
		var aim_dir: Vector2 = (_player_ref.global_position - muzzle.global_position).normalized()
		_play_sfx_at(&"drone_attack", muzzle.global_position)
		_spawn_enemy_projectile(muzzle.global_position, aim_dir, projectile_speed)

	_is_warning = false
	if expected_serial == _ai_serial and current_state != State.DEAD:
		current_state = State.CHASE if _can_see_player(true) else State.PATROL


func _update_engine_loop() -> void:
	if not has_node("/root/AudioManager"):
		return
	var dist: float = _distance_to_player()
	if not _engine_loop_active:
		if dist <= 820.0 or _player_ref == null:
			if AudioManager.start_loop_2d(&"drone_engine", _engine_loop_token, global_position):
				_engine_loop_active = true
	else:
		if _player_ref != null and dist > 880.0:
			_stop_engine_loop()
		else:
			AudioManager.update_loop_2d_position(_engine_loop_token, global_position)


func _stop_engine_loop() -> void:
	if _engine_loop_active and has_node("/root/AudioManager"):
		AudioManager.stop_loop_2d(_engine_loop_token)
	_engine_loop_active = false


func _on_animation_finished() -> void:
	if animated_sprite.animation == &"death":
		queue_free()


func _on_damaged(amount: int, knockback_dir: Vector2) -> void:
	super._on_damaged(amount, knockback_dir)
	if current_state != State.DEAD and health_component.current_health > 0:
		_play_sfx_at(&"drone_hurt", global_position)


func _get_hit_impact_type() -> StringName:
	return &"drone_hit"


func _get_death_vfx_type() -> StringName:
	return &"drone"


func _on_died() -> void:
	super._on_died()
	_stop_engine_loop()
	_play_sfx_at(&"drone_death", global_position)
	_is_warning = false
	animated_sprite.play(&"death")
