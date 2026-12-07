extends EnemyBase
class_name EliteRobot

## Kuchaytirilgan Elite Robot: 120 HP, 25 Damage, 300 Score, hujumdan oldin vizual ogohlantirish.

@export_group("Elite Robot")
@export var patrol_speed: float = 90.0
@export var chase_speed: float = 160.0
@export var gravity: float = 1200.0
@export var warn_duration: float = 0.38
@export var recovery_duration: float = 0.24

@onready var floor_check_ray: RayCast2D = $FloorCheckRay
@onready var wall_check_ray: RayCast2D = $WallCheckRay
@onready var melee_hitbox: Area2D = $MeleeHitbox
@onready var melee_shape: CollisionShape2D = $MeleeHitbox/CollisionShape2D

var _hurt_timer: float = 0.0
var _hurt_stun_cooldown: float = 0.0
var _turn_cooldown: float = 0.0
var _return_timer: float = 0.0
var _is_attacking: bool = false
var _attack_hit_applied: bool = false
var _ground_settled_frames: int = 0


func _init() -> void:
	use_directional_fov = true
	fov_degrees = 140.0
	rear_awareness_radius = 80.0
	detection_memory_duration = 2.6
	search_duration = 2.0


func _ready() -> void:
	super._ready()
	floor_check_ray.enabled = false
	wall_check_ray.enabled = false
	melee_shape.disabled = true
	melee_hitbox.body_entered.connect(_on_melee_body_entered)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	_update_ray_directions()


func reset_to_checkpoint_state() -> void:
	super.reset_to_checkpoint_state()
	if current_state == State.DEAD:
		return
	_is_attacking = false
	_attack_hit_applied = false
	_hurt_timer = 0.0
	_hurt_stun_cooldown = 0.0
	_turn_cooldown = 0.0
	_return_timer = 0.0
	_ground_settled_frames = 0
	melee_shape.set_deferred("disabled", true)
	current_state = State.PATROL
	_update_ray_directions()
	animated_sprite.play(&"idle")


func _refresh_nav_rays() -> void:
	floor_check_ray.force_raycast_update()
	wall_check_ray.force_raycast_update()


func _physics_process(delta: float) -> void:
	if current_state == State.DEAD:
		return

	if is_on_floor():
		_ground_settled_frames = mini(_ground_settled_frames + 1, 2)
	else:
		_ground_settled_frames = 0

	var settled: bool = _ground_settled_frames >= 2
	if not _should_step_ai(delta, settled):
		return

	var step_delta: float = _step_delta
	var tier: int = _ai_tier
	_tick_shared_timers(step_delta)
	if _hurt_stun_cooldown > 0.0:
		_hurt_stun_cooldown = maxf(0.0, _hurt_stun_cooldown - step_delta)
	if _turn_cooldown > 0.0:
		_turn_cooldown = maxf(0.0, _turn_cooldown - step_delta)

	if tier == AITier.DISTANT and current_state in [State.PATROL, State.IDLE]:
		if _can_see_player():
			current_state = State.CHASE
		else:
			velocity.x = 0.0
			_prev_global_x = global_position.x
			return

	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * step_delta, 900.0)

	match current_state:
		State.HURT:
			_hurt_timer -= step_delta
			velocity.x = move_toward(velocity.x, 0.0, 600.0 * step_delta)
			if _hurt_timer <= 0.0:
				if _can_see_player(true):
					current_state = State.CHASE
				elif _has_last_known_pos and _memory_timer > 0.0:
					_enter_search_state()
				else:
					current_state = State.PATROL
		State.ATTACK_WINDUP, State.ATTACK, State.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, 800.0 * step_delta)
		State.PATROL:
			_process_patrol()
		State.CHASE:
			_process_chase()
		State.SEARCH:
			_process_search(step_delta)
		State.RETURN:
			_process_return(step_delta)
		State.IDLE:
			velocity.x = 0.0
			if _can_see_player():
				current_state = State.CHASE

	_prev_global_x = global_position.x
	move_and_slide()
	var walk_sfx_allowed: bool = current_state in [State.PATROL, State.CHASE, State.SEARCH, State.RETURN] and _hurt_timer <= 0.0 and not _is_attacking
	_update_ground_footstep(step_delta, walk_sfx_allowed, &"elite_footstep", 0.38)
	_update_chase_alert(&"elite_alert")
	_update_animation()


func _enter_search_state() -> void:
	current_state = State.SEARCH
	_search_timer = search_duration


func _process_patrol() -> void:
	if _can_see_player():
		current_state = State.CHASE
		return

	if is_on_floor() and _turn_cooldown <= 0.0:
		_refresh_nav_rays()
		if wall_check_ray.is_colliding() or not floor_check_ray.is_colliding():
			_turn_cooldown = 0.22
			_face_direction(-_facing_dir)
			_update_ray_directions()

	velocity.x = _facing_dir * patrol_speed


func _process_chase() -> void:
	if not _can_see_player():
		if _has_last_known_pos and _memory_timer > 0.0:
			_enter_search_state()
		else:
			current_state = State.RETURN
			_return_timer = 4.5
		return

	if global_position.distance_to(_spawn_origin) > max_chase_distance and _distance_to_player() > detection_range * 0.9:
		current_state = State.RETURN
		_return_timer = 4.5
		return

	var dx: float = _player_ref.global_position.x - global_position.x
	if absf(dx) > 10.0:
		var dir_to_player: int = 1 if dx > 0.0 else -1
		if dir_to_player != _facing_dir:
			_face_direction(dir_to_player)
			_update_ray_directions()

	if _distance_to_player() <= attack_range and attack_cooldown_timer.is_stopped() and _has_clear_los_now():
		_start_attack_sequence()
		return

	if is_on_floor():
		_refresh_nav_rays()
		if wall_check_ray.is_colliding() or not floor_check_ray.is_colliding():
			velocity.x = 0.0
		elif absf(dx) <= 16.0:
			velocity.x = 0.0
		else:
			velocity.x = _facing_dir * chase_speed
	elif absf(dx) <= 16.0:
		velocity.x = 0.0
	else:
		velocity.x = _facing_dir * chase_speed


func _process_search(delta: float) -> void:
	if _can_see_player():
		current_state = State.CHASE
		return

	_search_timer -= delta
	if _search_timer <= 0.0 or _memory_timer <= 0.0 or not _has_last_known_pos:
		_has_last_known_pos = false
		current_state = State.RETURN
		_return_timer = 4.5
		return

	var dx: float = _last_known_player_pos.x - global_position.x
	if absf(dx) <= 24.0:
		velocity.x = 0.0
		return

	var desired_dir: int = 1 if dx > 0.0 else -1
	if desired_dir != _facing_dir:
		_face_direction(desired_dir)
		_update_ray_directions()

	if is_on_floor():
		_refresh_nav_rays()
		if wall_check_ray.is_colliding() or not floor_check_ray.is_colliding():
			velocity.x = 0.0
			return
	velocity.x = _facing_dir * patrol_speed


func _process_return(delta: float) -> void:
	if _can_see_player():
		current_state = State.CHASE
		return

	_return_timer -= delta
	var dx: float = _spawn_origin.x - global_position.x
	if absf(dx) <= 22.0 or _return_timer <= 0.0:
		velocity.x = 0.0
		current_state = State.PATROL
		return

	var desired_dir: int = 1 if dx > 0.0 else -1
	if desired_dir != _facing_dir:
		_face_direction(desired_dir)
		_update_ray_directions()

	if is_on_floor():
		_refresh_nav_rays()
		if wall_check_ray.is_colliding() or not floor_check_ray.is_colliding():
			velocity.x = 0.0
			current_state = State.PATROL
			return
	velocity.x = _facing_dir * patrol_speed


func _start_attack_sequence() -> void:
	if current_state == State.DEAD:
		return
	var expected_serial: int = _ai_serial
	current_state = State.ATTACK_WINDUP
	_is_attacking = true
	_attack_hit_applied = false
	attack_cooldown_timer.start(attack_cooldown)
	melee_shape.set_deferred("disabled", true)

	animated_sprite.modulate = Color(1.6, 0.4, 0.2, 1.0)
	animated_sprite.play(&"warn")
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	await tree.create_timer(warn_duration, false).timeout
	if expected_serial != _ai_serial or current_state != State.ATTACK_WINDUP or not is_instance_valid(self) or not _is_attacking:
		return

	animated_sprite.modulate = Color.WHITE
	if not _ensure_player_ref(0.0) or not _has_clear_los_now():
		_enter_recovery_state(expected_serial)
		return

	current_state = State.ATTACK
	animated_sprite.play(&"attack")
	melee_shape.disabled = false
	_play_sfx_at(&"elite_attack", melee_hitbox.global_position)
	for body in melee_hitbox.get_overlapping_bodies():
		if body is Player:
			_on_melee_body_entered(body)
			break

	await tree.create_timer(0.24, false).timeout
	if expected_serial != _ai_serial or current_state != State.ATTACK or not is_instance_valid(self):
		return
	melee_shape.set_deferred("disabled", true)


func _enter_recovery_state(expected_serial: int) -> void:
	melee_shape.set_deferred("disabled", true)
	if expected_serial != _ai_serial or current_state == State.DEAD or not is_instance_valid(self):
		return
	current_state = State.RECOVERY
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	await tree.create_timer(recovery_duration, false).timeout
	if expected_serial != _ai_serial or current_state != State.RECOVERY or not is_instance_valid(self):
		return
	_is_attacking = false
	if _can_see_player(true):
		current_state = State.CHASE
	elif _has_last_known_pos and _memory_timer > 0.0:
		_enter_search_state()
	else:
		current_state = State.PATROL


func _on_melee_body_entered(body: Node2D) -> void:
	if current_state != State.ATTACK or not _is_attacking or _attack_hit_applied:
		return
	if body is Player and _has_clear_los_now():
		_attack_hit_applied = true
		(body as Player).take_damage(damage, Vector2(_facing_dir, -0.35))


func _on_animation_finished() -> void:
	if animated_sprite.animation == &"attack":
		if current_state == State.ATTACK:
			_enter_recovery_state(_ai_serial)
		else:
			_is_attacking = false
			melee_shape.set_deferred("disabled", true)
	elif animated_sprite.animation == &"death":
		queue_free()


func _update_ray_directions() -> void:
	floor_check_ray.position.x = 22.0 * float(_facing_dir)
	wall_check_ray.target_position.x = 28.0 * float(_facing_dir)
	melee_hitbox.position.x = 32.0 * float(_facing_dir)
	animated_sprite.offset.x = 21.0 * float(_facing_dir)


func _update_animation() -> void:
	if current_state in [State.DEAD, State.ATTACK_WINDUP, State.ATTACK, State.RECOVERY, State.HURT]:
		return
	var next_anim: StringName = &"walk" if absf(velocity.x) > 8.0 else &"idle"
	if animated_sprite.animation != next_anim:
		animated_sprite.play(next_anim)


func _on_damaged(amount: int, knockback_dir: Vector2) -> void:
	super._on_damaged(amount, knockback_dir)
	if current_state == State.DEAD:
		return
	if health_component.current_health > 0:
		_play_sfx_at(&"elite_hurt", global_position)
	# Hyper-armor: ATTACK_WINDUP va ATTACK vaqtida hamda recovery/stun-lock himoyasi bilan uzilmaydi
	if current_state not in [State.ATTACK_WINDUP, State.ATTACK, State.RECOVERY] and _hurt_stun_cooldown <= 0.0:
		_hurt_stun_cooldown = 0.75
		current_state = State.HURT
		_hurt_timer = 0.14
		_update_ray_directions()
		velocity.x = signf(knockback_dir.x) * 90.0 if not is_zero_approx(knockback_dir.x) else 0.0
		animated_sprite.play(&"hurt")


func _get_hit_impact_type() -> StringName:
	if current_state in [State.ATTACK_WINDUP, State.ATTACK, State.RECOVERY]:
		return &"elite_armor"
	return &"elite_hit"


func _get_death_vfx_type() -> StringName:
	return &"elite"


func _on_died() -> void:
	super._on_died()
	_play_sfx_at(&"elite_death", global_position)
	_is_attacking = false
	melee_shape.set_deferred("disabled", true)
	animated_sprite.modulate = Color.WHITE
	animated_sprite.play(&"death")
