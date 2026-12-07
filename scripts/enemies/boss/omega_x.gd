extends CharacterBody2D
class_name OmegaXBoss

## FINAL BOSS — OMEGA-X (Central AI Guardian).
## 1000 HP, 3 fazali State Machine: Ta'qib, Yaqin Zarba (Cleave), Plasma Attack, Laser Beam, Ground Slam, Drone Summoning.

signal boss_health_changed(current_health: int, max_health: int)
signal boss_phase_changed(phase_number: int, phase_title: String)
signal boss_death_started
signal boss_defeated(score_reward: int)
signal summon_drone_requested(spawn_pos: Vector2)

enum Phase {
	PHASE_1_DEFENSE = 1,
	PHASE_2_ATTACK = 2,
	PHASE_3_OVERLOAD = 3,
}

enum BossState {
	DORMANT,
	IDLE,
	MOVE,
	ATTACK,
	PHASE_TRANSITION,
	DEAD,
}

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/weapons/projectile.tscn")
const LASER_LOOP_TOKEN: StringName = &"omega_x_laser_loop"

@export var score_reward: int = 5000
@export var move_speed: float = 95.0
@export var contact_damage: int = 15
@export var melee_damage: int = 20
@export var arena_left_x: float = 3660.0
@export var arena_right_x: float = 4780.0
@export var floor_y: float = 576.0

@onready var health_component: HealthComponent = $HealthComponent
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var contact_area: Area2D = $ContactArea
@onready var contact_shape: CollisionShape2D = $ContactArea/CollisionShape2D
@onready var melee_hitbox: Area2D = $MeleeHitbox
@onready var melee_shape: CollisionShape2D = $MeleeHitbox/CollisionShape2D
@onready var muzzle: Marker2D = $Muzzle
@onready var laser_area: Area2D = $LaserArea
@onready var laser_warning_glow: ColorRect = $LaserArea/WarningGlow
@onready var laser_warning: ColorRect = $LaserArea/WarningLine
@onready var laser_beam: ColorRect = $LaserArea/BeamVisual
@onready var laser_beam_core: ColorRect = $LaserArea/BeamVisual/BeamCore
@onready var laser_shape: CollisionShape2D = $LaserArea/CollisionShape2D
@onready var action_timer: Timer = $ActionTimer
@onready var core_aura: CPUParticles2D = $CoreAura
@onready var phase_sparks: CPUParticles2D = $PhaseSparks
@onready var slam_particles: CPUParticles2D = $SlamParticles
@onready var death_burst: CPUParticles2D = $DeathBurst

var current_phase: Phase = Phase.PHASE_1_DEFENSE
var current_state: BossState = BossState.DORMANT

var _player_ref: Player = null
var _origin_pos: Vector2
var _facing_dir: int = -1
var _attack_cycle: int = 0
var _active_drones: int = 0
var _laser_active: bool = false
var _melee_active: bool = false
var _melee_hit_applied: bool = false
var _contact_cooldown: float = 0.0
var _hurt_anim_playing: bool = false
var _hurt_anim_cooldown: float = 0.0
var _death_handled: bool = false
var _defeat_emitted: bool = false
var _is_closing_in: bool = true
var _action_serial: int = 0
var _pulse_time: float = 0.0
var _boss_material: ShaderMaterial = null
var _flash_tween: Tween
var _slam_tween: Tween
var _warn_tween: Tween
var _active_temp_nodes: Array[Node] = []
var _footstep_timer: float = 0.0
var _was_laser_loop_active: bool = false


func _ready() -> void:
	add_to_group(&"enemies")
	add_to_group(&"boss")
	_origin_pos = global_position
	floor_y = _origin_pos.y
	if animated_sprite.material is ShaderMaterial:
		_boss_material = (animated_sprite.material as ShaderMaterial).duplicate() as ShaderMaterial
		animated_sprite.material = _boss_material

	_set_laser_warning_visible(false)
	laser_beam.visible = false
	laser_area.scale = Vector2.ONE
	laser_shape.disabled = true
	melee_shape.disabled = true
	contact_shape.disabled = true
	action_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	_face_dir(-1)
	_apply_phase_visuals(Phase.PHASE_1_DEFENSE)

	health_component.health_changed.connect(_on_health_changed)
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)
	action_timer.timeout.connect(_on_action_timer_timeout)
	animated_sprite.animation_finished.connect(_on_animation_finished)

	if has_node("/root/SettingsManager"):
		SettingsManager.visual_effects_changed.connect(_on_visual_effects_changed)

	# FinalBattle darajasida Player sahnada Boss dan keyin joylashgani sababli deferred va runtime da qidiriladi.
	_ensure_player_ref()
	call_deferred(&"_ensure_player_ref")
	set_process(current_state != BossState.DORMANT and current_state != BossState.DEAD)


func _exit_tree() -> void:
	_stop_laser_loop()


func _ensure_player_ref() -> bool:
	if _player_ref != null and is_instance_valid(_player_ref):
		return true
	var players: Array[Node] = get_tree().get_nodes_in_group(&"player")
	for p in players:
		if p is Player:
			_player_ref = p as Player
			return true
	var search_root: Node = get_tree().current_scene
	if search_root == null:
		search_root = get_parent()
	if search_root != null:
		var found: Node = search_root.find_child("Player", true, false)
		if found is Player:
			_player_ref = found as Player
			return true
	return false


func _process(delta: float) -> void:
	if _hurt_anim_cooldown > 0.0:
		_hurt_anim_cooldown = maxf(0.0, _hurt_anim_cooldown - delta)
	if _contact_cooldown > 0.0:
		_contact_cooldown = maxf(0.0, _contact_cooldown - delta)

	if _boss_material == null:
		return

	if current_state == BossState.DEAD or not _are_vfx_enabled():
		_boss_material.set_shader_parameter(&"core_pulse", 0.0)
		if current_state == BossState.DEAD and _hurt_anim_cooldown <= 0.0 and _contact_cooldown <= 0.0 and (_flash_tween == null or not _flash_tween.is_running()):
			set_process(false)
		return
	if current_state == BossState.DORMANT:
		_boss_material.set_shader_parameter(&"core_pulse", 0.04)
		set_process(false)
		return

	_pulse_time += delta
	var pulse_val: float = 0.04
	if current_state != BossState.DORMANT:
		match current_phase:
			Phase.PHASE_1_DEFENSE:
				pulse_val = 0.06 + 0.03 * sin(_pulse_time * 2.4)
			Phase.PHASE_2_ATTACK:
				pulse_val = 0.14 + 0.10 * sin(_pulse_time * 4.5)
			Phase.PHASE_3_OVERLOAD:
				pulse_val = 0.26 + 0.22 * sin(_pulse_time * 9.5)
	if current_state == BossState.PHASE_TRANSITION:
		pulse_val += 0.18
	_boss_material.set_shader_parameter(&"core_pulse", pulse_val)


func activate_boss() -> void:
	if current_state != BossState.DORMANT:
		return
	_ensure_player_ref()
	current_phase = Phase.PHASE_1_DEFENSE
	current_state = BossState.MOVE
	_is_closing_in = true
	contact_shape.set_deferred("disabled", false)
	if _player_ref != null:
		_face_dir(1 if _player_ref.global_position.x >= global_position.x else -1)
	else:
		_face_dir(-1)
	_apply_phase_visuals(Phase.PHASE_1_DEFENSE)
	set_process(true)
	animated_sprite.play(&"walk")
	boss_health_changed.emit(health_component.current_health, health_component.max_health)
	boss_phase_changed.emit(1, "1-FAZA — HIMOYA REJIMI")
	_play_sfx(&"boss_activate", global_position)
	var phase1_serial: int = _action_serial
	get_tree().create_timer(0.42, false).timeout.connect(func() -> void:
		if is_instance_valid(self) and phase1_serial == _action_serial and current_state != BossState.DORMANT and current_state != BossState.DEAD and current_phase == Phase.PHASE_1_DEFENSE:
			_play_sfx(&"boss_phase_01", global_position)
	, CONNECT_ONE_SHOT)
	action_timer.start(0.85)


func reset_boss() -> void:
	_action_serial += 1
	action_timer.stop()
	_stop_laser_loop()
	_kill_active_tweens()
	_clear_temp_effects()
	_footstep_timer = 0.0
	_laser_active = false
	_melee_active = false
	_melee_hit_applied = false
	_contact_cooldown = 0.0
	_hurt_anim_playing = false
	_hurt_anim_cooldown = 0.0
	_death_handled = false
	_defeat_emitted = false
	_is_closing_in = true
	_set_laser_warning_visible(false)
	laser_beam.visible = false
	laser_shape.set_deferred("disabled", true)
	melee_shape.set_deferred("disabled", true)
	contact_shape.set_deferred("disabled", true)

	global_position = _origin_pos
	floor_y = _origin_pos.y
	velocity = Vector2.ZERO
	_attack_cycle = 0
	_active_drones = 0
	current_phase = Phase.PHASE_1_DEFENSE
	current_state = BossState.DORMANT
	collision_shape.set_deferred("disabled", false)
	animated_sprite.modulate = Color.WHITE
	if _boss_material != null:
		_boss_material.set_shader_parameter(&"hit_flash", 0.0)
	_face_dir(-1)
	animated_sprite.play(&"idle")
	_apply_phase_visuals(Phase.PHASE_1_DEFENSE)
	health_component.reset_health()
	set_process(false)


func register_drone_died() -> void:
	_active_drones = maxi(0, _active_drones - 1)


func take_damage(amount: int, knockback_dir: Vector2 = Vector2.ZERO) -> bool:
	if current_state == BossState.DORMANT or current_state == BossState.DEAD or current_state == BossState.PHASE_TRANSITION:
		return false
	return health_component.take_damage(amount, knockback_dir)


func _physics_process(delta: float) -> void:
	if current_state == BossState.DORMANT or current_state == BossState.DEAD:
		return

	_ensure_player_ref()

	if _laser_active:
		if _was_laser_loop_active and has_node("/root/AudioManager"):
			AudioManager.update_loop_2d_position(LASER_LOOP_TOKEN, muzzle.global_position)
		for body in laser_area.get_overlapping_bodies():
			if body is Player:
				(body as Player).take_damage(22, Vector2(_facing_dir, -0.3))

	if _melee_active and not _melee_hit_applied:
		for body in melee_hitbox.get_overlapping_bodies():
			if body is Player and _try_melee_hit_player(body as Player):
				break

	if current_state != BossState.PHASE_TRANSITION and _contact_cooldown <= 0.0:
		for body in contact_area.get_overlapping_bodies():
			if body is Player:
				var p := body as Player
				if not p.health_component.is_dead():
					var push_dir: float = signf(p.global_position.x - global_position.x)
					if is_zero_approx(push_dir):
						push_dir = float(_facing_dir)
					if p.take_damage(contact_damage, Vector2(push_dir, -0.45)):
						_contact_cooldown = 0.55
						break

	var stepped_walk: bool = false
	if current_state in [BossState.IDLE, BossState.MOVE]:
		if _player_ref != null and not _player_ref.health_component.is_dead():
			var dir_x: float = signf(_player_ref.global_position.x - global_position.x)
			if not is_zero_approx(dir_x):
				_face_dir(1 if dir_x >= 0.0 else -1)

			var speed_mult: float = 1.0
			var stop_dist: float = 130.0
			if current_phase == Phase.PHASE_2_ATTACK:
				speed_mult = 1.25
				stop_dist = 120.0
			elif current_phase == Phase.PHASE_3_OVERLOAD:
				speed_mult = 1.45
				stop_dist = 105.0

			var dist_x: float = absf(_player_ref.global_position.x - global_position.x)
			var player_elevated: bool = _player_ref.global_position.y < floor_y - 80.0
			var effective_stop: float = 205.0 if player_elevated else stop_dist
			if _is_closing_in and dist_x <= effective_stop:
				_is_closing_in = false
			elif not _is_closing_in and dist_x >= effective_stop + 32.0:
				_is_closing_in = true

			var move_dir: float = dir_x if not is_zero_approx(dir_x) else float(_facing_dir)
			if player_elevated and dist_x < 155.0:
				# Platforma ostida tiqilib qolmaslik uchun aniq nishon masofasiga siljiydi
				var step_away: float = -move_dir
				if global_position.x + step_away * 140.0 < arena_left_x + 80.0:
					step_away = 1.0
				elif global_position.x + step_away * 140.0 > arena_right_x - 80.0:
					step_away = -1.0
				velocity.x = step_away * move_speed * speed_mult
			else:
				velocity.x = move_dir * move_speed * speed_mult if _is_closing_in else 0.0
			var prev_x: float = global_position.x
			global_position.x = clampf(global_position.x + velocity.x * delta, arena_left_x + 80.0, arena_right_x - 80.0)
			global_position.y = floor_y
			var moved_real: bool = absf(global_position.x - prev_x) > 0.1

			if not _hurt_anim_playing:
				var move_anim: StringName = &"walk" if absf(velocity.x) > 1.0 else &"idle"
				if animated_sprite.animation != move_anim:
					animated_sprite.play(move_anim)
				if move_anim == &"walk" and moved_real:
					stepped_walk = true

			# Kafolat: Boss harakatsiz qolib ketmasligi uchun action_timer to'xtagan bo'lsa qayta yoqiladi.
			if action_timer.is_stopped():
				action_timer.start(0.45)
		else:
			velocity.x = 0.0
			if not _hurt_anim_playing and animated_sprite.animation != &"idle":
				animated_sprite.play(&"idle")

	if stepped_walk:
		_footstep_timer -= delta
		if _footstep_timer <= 0.0:
			_play_sfx(&"boss_footstep", global_position)
			_footstep_timer = 0.48
	else:
		_footstep_timer = minf(_footstep_timer, 0.10)


func _face_dir(dir: int) -> void:
	_facing_dir = 1 if dir >= 0 else -1
	# Frost Guardian asl kadrlari chapga qaragan holda chizilgan
	animated_sprite.flip_h = _facing_dir > 0
	muzzle.position.x = 62.0 * float(_facing_dir)
	if not _laser_active:
		laser_area.scale = Vector2.ONE
		laser_area.rotation = 0.0 if _facing_dir > 0 else PI
	melee_hitbox.position.x = 78.0 * float(_facing_dir)


func _on_health_changed(current_hp: int, max_hp: int) -> void:
	boss_health_changed.emit(current_hp, max_hp)
	if current_hp <= 0 or current_state == BossState.DEAD or current_state == BossState.PHASE_TRANSITION:
		return

	var ratio: float = float(current_hp) / float(max_hp)
	if current_phase == Phase.PHASE_1_DEFENSE and ratio <= 0.70:
		_enter_phase(Phase.PHASE_2_ATTACK, "2-FAZA — HUJUM REJIMI")
	elif current_phase == Phase.PHASE_2_ATTACK and ratio <= 0.30:
		_enter_phase(Phase.PHASE_3_OVERLOAD, "3-FAZA — ORTIQCHA YUKLAMA")


func _enter_phase(new_phase: Phase, title: String) -> void:
	_action_serial += 1
	_stop_laser_loop()
	current_phase = new_phase
	current_state = BossState.PHASE_TRANSITION
	action_timer.stop()
	_kill_slam_tween()
	_kill_warn_tween()
	_attack_cycle = 0 if new_phase == Phase.PHASE_2_ATTACK else -1
	global_position.y = floor_y
	velocity = Vector2.ZERO
	_hurt_anim_playing = false
	_laser_active = false
	_melee_active = false
	_set_laser_warning_visible(false)
	laser_beam.visible = false
	laser_shape.set_deferred("disabled", true)
	melee_shape.set_deferred("disabled", true)

	boss_phase_changed.emit(int(new_phase), title)
	if new_phase == Phase.PHASE_2_ATTACK:
		_play_sfx(&"boss_phase_02", global_position)
	elif new_phase == Phase.PHASE_3_OVERLOAD:
		_play_sfx(&"boss_phase_03", global_position)
	animated_sprite.play(&"phase_transition")
	GameFeel.trigger_impact(self, global_position + Vector2(0.0, -64.0), Vector2.UP, &"boss_phase")
	_trigger_camera_shake(5.0, 0.25)
	_apply_phase_visuals(new_phase)
	_trigger_hit_flash(0.65, 0.38, Color(1.0, 0.72, 0.92, 1.0))

	var phase_serial: int = _action_serial
	await get_tree().create_timer(1.1, false).timeout

	if phase_serial != _action_serial or current_state != BossState.PHASE_TRANSITION or health_component.is_dead() or not is_instance_valid(self):
		return
	current_state = BossState.MOVE
	animated_sprite.play(&"walk")
	action_timer.start(0.55)


func _on_action_timer_timeout() -> void:
	if current_state in [BossState.DORMANT, BossState.DEAD, BossState.PHASE_TRANSITION, BossState.ATTACK]:
		return
	if not _ensure_player_ref() or _player_ref.health_component.is_dead():
		if animated_sprite.animation != &"idle":
			animated_sprite.play(&"idle")
		if current_state != BossState.DORMANT and current_state != BossState.DEAD:
			action_timer.start(0.4)
		return

	_action_serial += 1
	var my_serial: int = _action_serial
	_hurt_anim_playing = false
	_face_dir(1 if _player_ref.global_position.x >= global_position.x else -1)
	_attack_cycle += 1

	var dist_x: float = absf(_player_ref.global_position.x - global_position.x)
	var dist_y: float = absf(_player_ref.global_position.y - floor_y)
	var player_elevated: bool = _player_ref.global_position.y < floor_y - 80.0
	var player_is_close: bool = not player_elevated and dist_x <= 170.0 and dist_y <= 110.0

	match current_phase:
		Phase.PHASE_1_DEFENSE:
			if player_elevated:
				await _do_plasma_attack(1, 360.0, my_serial)
			elif player_is_close and _attack_cycle % 2 == 1:
				await _do_melee_cleave(my_serial)
			elif _attack_cycle % 3 == 0:
				await _do_ground_slam(my_serial)
			else:
				await _do_plasma_attack(1, 360.0, my_serial)
			_schedule_next_action(1.15, my_serial)
		Phase.PHASE_2_ATTACK:
			var step: int = _attack_cycle % 4
			if player_elevated:
				if step == 1:
					await _do_laser_beam(0.65, 0.9, my_serial)
				elif step == 2 and _active_drones < 2:
					await _do_summon_drone(my_serial)
				elif step == 3:
					await _do_laser_beam(0.65, 0.9, my_serial)
				else:
					await _do_plasma_attack(3, 400.0, my_serial)
			elif player_is_close and step != 1:
				await _do_melee_cleave(my_serial)
			elif step == 0:
				await _do_plasma_attack(3, 400.0, my_serial)
			elif step == 1:
				await _do_laser_beam(0.65, 0.9, my_serial)
			elif step == 2:
				if _active_drones < 2:
					await _do_summon_drone(my_serial)
				else:
					await _do_ground_slam(my_serial)
			else:
				await _do_ground_slam(my_serial)
			_schedule_next_action(0.95, my_serial)
		Phase.PHASE_3_OVERLOAD:
			var step3: int = _attack_cycle % 4
			if player_elevated:
				if step3 == 1 or step3 == 0:
					await _do_laser_beam(0.52, 1.05, my_serial)
				elif step3 == 3 and _active_drones < 2:
					await _do_summon_drone(my_serial)
				else:
					await _do_plasma_attack(3, 460.0, my_serial)
			elif step3 == 0:
				await _do_ground_slam(my_serial)
			elif step3 == 1:
				await _do_laser_beam(0.52, 1.05, my_serial)
			elif step3 == 2:
				if player_is_close:
					await _do_melee_cleave(my_serial)
				else:
					await _do_plasma_attack(3, 460.0, my_serial)
			else:
				if _active_drones < 2:
					await _do_summon_drone(my_serial)
				else:
					await _do_ground_slam(my_serial)
			_schedule_next_action(0.75, my_serial)


func _schedule_next_action(delay: float, expected_serial: int) -> void:
	if expected_serial != _action_serial:
		return
	if current_state == BossState.DEAD or current_state == BossState.DORMANT or current_state == BossState.PHASE_TRANSITION:
		return
	current_state = BossState.MOVE
	animated_sprite.play(&"idle")
	action_timer.start(delay)


func _do_melee_cleave(expected_serial: int) -> void:
	current_state = BossState.ATTACK
	velocity = Vector2.ZERO
	_melee_active = false
	_melee_hit_applied = false

	# Hujumdan oldin vizual ogohlantirish
	animated_sprite.play(&"laser_charge")
	_trigger_hit_flash(0.45, 0.28, Color(1.0, 0.55, 0.25, 1.0))
	await get_tree().create_timer(0.32, false).timeout
	if expected_serial != _action_serial or current_state != BossState.ATTACK or health_component.is_dead() or not is_instance_valid(self):
		return

	if _ensure_player_ref():
		_face_dir(1 if _player_ref.global_position.x >= global_position.x else -1)
	animated_sprite.play(&"plasma_attack")
	_play_sfx(&"boss_melee_swing", melee_hitbox.global_position)
	await get_tree().create_timer(0.24, false).timeout
	if expected_serial != _action_serial or current_state != BossState.ATTACK or health_component.is_dead() or not is_instance_valid(self):
		return

	_melee_active = true
	melee_shape.set_deferred("disabled", false)
	for body in melee_hitbox.get_overlapping_bodies():
		if body is Player and not _melee_hit_applied:
			if _try_melee_hit_player(body as Player):
				break
	_trigger_camera_shake(2.6, 0.16)
	await get_tree().create_timer(0.22, false).timeout

	_melee_active = false
	melee_shape.set_deferred("disabled", true)
	if expected_serial != _action_serial or current_state == BossState.DEAD or health_component.is_dead():
		return
	await get_tree().create_timer(0.22, false).timeout


func _do_plasma_attack(count: int, speed: float, expected_serial: int) -> void:
	current_state = BossState.ATTACK
	velocity = Vector2.ZERO
	animated_sprite.play(&"plasma_attack")
	_play_sfx(&"boss_plasma_charge", muzzle.global_position)
	_trigger_hit_flash(0.35, 0.25, Color(0.75, 0.95, 1.0, 1.0))
	await get_tree().create_timer(0.38, false).timeout
	if expected_serial != _action_serial or current_state != BossState.ATTACK or health_component.is_dead() or not is_instance_valid(self):
		return
	if not _ensure_player_ref() or _player_ref.health_component.is_dead():
		return

	var player_elevated: bool = _player_ref.global_position.y < floor_y - 80.0
	var spawn_origin: Vector2 = muzzle.global_position
	if player_elevated:
		# Yelka zambarak nuqtasi catwalk balandligidan (y=448) yuqorida joylashadi
		spawn_origin = Vector2(global_position.x + 28.0 * float(_facing_dir), floor_y - 144.0)
	elif absf(_player_ref.global_position.x - global_position.x) < 90.0:
		spawn_origin = Vector2(global_position.x + 24.0 * float(_facing_dir), muzzle.global_position.y)

	var target_point: Vector2 = _player_ref.global_position + (Vector2(0.0, -4.0) if player_elevated else Vector2.ZERO)
	var base_dir: Vector2 = (target_point - spawn_origin).normalized()
	if base_dir.is_zero_approx():
		base_dir = Vector2(float(_facing_dir), 0.0)
	_play_sfx(&"boss_plasma_fire", spawn_origin)
	for i in range(count):
		var spread_angle: float = 0.0
		if count > 1:
			spread_angle = (float(i) - float(count - 1) * 0.5) * 0.16
		_spawn_boss_projectile(spawn_origin, base_dir.rotated(spread_angle), speed, 18)

	await get_tree().create_timer(0.28, false).timeout


func _do_laser_beam(warn_time: float, active_time: float, expected_serial: int) -> void:
	current_state = BossState.ATTACK
	velocity = Vector2.ZERO
	action_timer.stop()
	_laser_active = false
	_stop_laser_loop()
	laser_beam.visible = false
	laser_shape.set_deferred("disabled", true)
	laser_area.scale = Vector2.ONE
	var locked_angle: float = 0.0 if _facing_dir > 0 else PI
	if _ensure_player_ref() and not _player_ref.health_component.is_dead():
		var aim_target: Vector2
		if _player_ref.global_position.y < floor_y - 80.0:
			aim_target = _player_ref.global_position + Vector2(0.0, -4.0)
		else:
			aim_target = Vector2(_player_ref.global_position.x, minf(_player_ref.global_position.y - 6.0, floor_y - 46.0))
		_face_dir(1 if aim_target.x >= global_position.x else -1)
		locked_angle = (aim_target - laser_area.global_position).angle()
	laser_area.rotation = locked_angle

	animated_sprite.play(&"laser_charge")
	_set_laser_warning_visible(true)
	_play_sfx(&"boss_laser_charge", muzzle.global_position)
	await get_tree().create_timer(warn_time, false).timeout
	_set_laser_warning_visible(false)
	if expected_serial != _action_serial or current_state != BossState.ATTACK or health_component.is_dead() or not is_instance_valid(self):
		return

	laser_area.rotation = locked_angle
	animated_sprite.play(&"laser_fire")
	laser_beam.visible = true
	laser_shape.set_deferred("disabled", false)
	_laser_active = true
	_play_sfx(&"boss_laser_fire", muzzle.global_position)
	_start_laser_loop()
	for body in laser_area.get_overlapping_bodies():
		if body is Player:
			(body as Player).take_damage(22, Vector2(_facing_dir, -0.3))
	_trigger_camera_shake(2.2, 0.2)
	await get_tree().create_timer(active_time, false).timeout

	_laser_active = false
	_stop_laser_loop()
	laser_beam.visible = false
	laser_shape.set_deferred("disabled", true)
	if expected_serial != _action_serial or current_state == BossState.DEAD or health_component.is_dead():
		return
	_play_sfx(&"boss_laser_end", muzzle.global_position)


func _do_ground_slam(expected_serial: int) -> void:
	current_state = BossState.ATTACK
	velocity = Vector2.ZERO
	animated_sprite.play(&"ground_slam")
	_play_sfx(&"boss_slam_windup", global_position)
	_trigger_hit_flash(0.42, 0.30, Color(1.0, 0.45, 0.18, 1.0))

	_kill_slam_tween()
	_slam_tween = create_tween()
	_slam_tween.tween_property(self, "global_position:y", floor_y - 42.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_slam_tween.tween_property(self, "global_position:y", floor_y, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _slam_tween.finished
	if expected_serial != _action_serial or current_state != BossState.ATTACK or health_component.is_dead() or not is_instance_valid(self):
		global_position.y = floor_y
		return
	global_position.y = floor_y
	if _are_vfx_enabled():
		slam_particles.amount = 22 if _get_vfx_quality() >= 2 else 12
		slam_particles.restart()
	_play_sfx(&"boss_slam_impact", global_position)
	if current_phase == Phase.PHASE_3_OVERLOAD:
		_play_sfx(&"boss_overload_attack", global_position)
	GameFeel.trigger_hitstop(self, 0.040, 0.92)
	GameFeel.trigger_impact(self, global_position + Vector2(0.0, -8.0), Vector2.UP, &"boss_slam")
	_trigger_camera_shake(6.0, 0.18)

	# Yaqin masofadagi zarba + chap va o'ngga sakrab o'tiladigan yer zarbasi snaryadlari
	if _ensure_player_ref() and not _player_ref.health_component.is_dead():
		var dx: float = _player_ref.global_position.x - global_position.x
		var dy: float = absf(_player_ref.global_position.y - floor_y)
		if absf(dx) <= 135.0 and dy <= 96.0:
			var push_x: float = signf(dx) if not is_zero_approx(dx) else float(_facing_dir)
			_player_ref.take_damage(22, Vector2(push_x, -0.45))

	_spawn_boss_projectile(Vector2(global_position.x - 36.0, floor_y - 16.0), Vector2.LEFT, 330.0, 22)
	_spawn_boss_projectile(Vector2(global_position.x + 36.0, floor_y - 16.0), Vector2.RIGHT, 330.0, 22)
	await get_tree().create_timer(0.24, false).timeout


func _do_summon_drone(expected_serial: int) -> void:
	current_state = BossState.ATTACK
	velocity = Vector2.ZERO
	animated_sprite.play(&"laser_charge")
	_trigger_hit_flash(0.38, 0.25, Color(1.0, 0.25, 0.72, 1.0))
	await get_tree().create_timer(0.22, false).timeout
	if expected_serial != _action_serial or current_state != BossState.ATTACK or health_component.is_dead() or not is_instance_valid(self):
		return
	if _active_drones >= 2:
		return
	_active_drones += 1
	var offset_x: float = -120.0 if _active_drones % 2 == 1 else 120.0
	var spawn_x: float = clampf(global_position.x + offset_x, arena_left_x + 100.0, arena_right_x - 100.0)
	if _player_ref != null and is_instance_valid(_player_ref) and absf(spawn_x - _player_ref.global_position.x) < 90.0:
		spawn_x = clampf(global_position.x - offset_x, arena_left_x + 100.0, arena_right_x - 100.0)
	_play_sfx(&"boss_drone_summon", global_position)
	summon_drone_requested.emit(Vector2(spawn_x, floor_y - 220.0))
	await get_tree().create_timer(0.25, false).timeout


func _spawn_boss_projectile(origin: Vector2, dir: Vector2, speed: float, dmg: int) -> void:
	var proj := PROJECTILE_SCENE.instantiate() as Projectile
	var parent_node: Node = get_tree().current_scene
	if parent_node == null:
		parent_node = get_tree().root
	parent_node.add_child(proj)
	_active_temp_nodes.append(proj)
	proj.launch(origin, dir, speed, dmg, true, self, false)


func _clear_temp_effects() -> void:
	for n in _active_temp_nodes:
		if is_instance_valid(n):
			if n.has_method("recycle_immediately"):
				n.recycle_immediately()
			else:
				n.queue_free()
	_active_temp_nodes.clear()


func _on_damaged(_amount: int, _knockback_dir: Vector2) -> void:
	if current_state == BossState.DEAD:
		return
	if health_component.current_health > 0 and not health_component.is_dead():
		_play_sfx(&"boss_hurt", global_position)
	_trigger_hit_flash(0.88, 0.12, Color(1.0, 0.85, 0.90, 1.0))
	if current_state in [BossState.IDLE, BossState.MOVE] and _hurt_anim_cooldown <= 0.0 and not _hurt_anim_playing:
		_hurt_anim_playing = true
		_hurt_anim_cooldown = 0.90
		animated_sprite.play(&"hurt")


func _on_died() -> void:
	if _death_handled or current_state == BossState.DEAD:
		return
	_action_serial += 1
	_death_handled = true
	current_state = BossState.DEAD
	action_timer.stop()
	_stop_laser_loop()
	_kill_active_tweens()
	_clear_temp_effects()
	global_position.y = floor_y
	velocity = Vector2.ZERO
	_hurt_anim_playing = false
	_laser_active = false
	_melee_active = false
	_set_laser_warning_visible(false)
	laser_beam.visible = false
	core_aura.emitting = false
	core_aura.visible = false
	phase_sparks.emitting = false
	phase_sparks.visible = false
	laser_shape.set_deferred("disabled", true)
	melee_shape.set_deferred("disabled", true)
	contact_shape.set_deferred("disabled", true)
	collision_shape.set_deferred("disabled", true)
	animated_sprite.modulate = Color.WHITE
	if _boss_material != null:
		_boss_material.set_shader_parameter(&"hit_flash", 0.0)
	boss_death_started.emit()
	animated_sprite.play(&"death")
	_play_sfx(&"boss_death", global_position)
	var death_q: int = _get_vfx_quality()
	if death_q > 0:
		death_burst.amount = 32 if death_q >= 2 else 18
		death_burst.restart()
	GameFeel.trigger_hitstop(self, 0.060, 0.95)
	GameFeel.trigger_death_feedback(self, global_position + Vector2(0.0, -68.0), &"boss")
	_trigger_camera_shake(9.0, 0.35)
	var explosion_pos: Vector2 = global_position
	var tree_ref: SceneTree = get_tree()
	if tree_ref != null:
		tree_ref.create_timer(0.32, false).timeout.connect(func() -> void:
			if has_node("/root/AudioManager") and is_instance_valid(self) and current_state == BossState.DEAD:
				AudioManager.play_sfx_at(&"boss_explosion", explosion_pos)
		, CONNECT_ONE_SHOT)


func _apply_phase_visuals(phase: Phase) -> void:
	var q: int = _get_vfx_quality()
	var is_live_boss: bool = current_state != BossState.DORMANT and current_state != BossState.DEAD
	var vfx_on: bool = q > 0 and is_live_boss
	match phase:
		Phase.PHASE_2_ATTACK:
			_set_boss_palette(
				Color(0.11, 0.06, 0.15, 1.0),
				Color(0.58, 0.45, 0.64, 1.0),
				Color(0.24, 0.02, 0.16, 1.0),
				Color(1.0, 0.04, 0.44, 1.0),
				Color(1.0, 0.80, 0.90, 1.0),
				0.80,
				0.94
			)
			core_aura.color = Color(1.0, 0.12, 0.48, 0.78)
			core_aura.amount = 10 if q >= 2 else 5
			core_aura.visible = vfx_on
			core_aura.emitting = vfx_on
			laser_warning_glow.color = Color(1.0, 0.12, 0.50, 0.28)
			laser_warning.color = Color(1.0, 0.35, 0.68, 0.92)
			laser_beam.color = Color(1.0, 0.06, 0.38, 0.94)
			laser_beam_core.color = Color(1.0, 0.85, 0.95, 0.98)
			laser_beam.offset_top = -12.0
			laser_beam.offset_bottom = 12.0
			laser_beam_core.offset_top = 8.0
			laser_beam_core.offset_bottom = 16.0
			phase_sparks.emitting = false
			phase_sparks.visible = false
		Phase.PHASE_3_OVERLOAD:
			_set_boss_palette(
				Color(0.14, 0.05, 0.05, 1.0),
				Color(0.62, 0.44, 0.38, 1.0),
				Color(0.32, 0.04, 0.00, 1.0),
				Color(1.0, 0.28, 0.04, 1.0),
				Color(1.0, 0.92, 0.58, 1.0),
				0.76,
				0.96
			)
			core_aura.color = Color(1.0, 0.42, 0.08, 0.88)
			core_aura.amount = 12 if q >= 2 else 6
			core_aura.visible = vfx_on
			core_aura.emitting = vfx_on
			laser_warning_glow.color = Color(1.0, 0.35, 0.05, 0.32)
			laser_warning.color = Color(1.0, 0.68, 0.22, 0.95)
			laser_beam.color = Color(1.0, 0.22, 0.05, 0.96)
			laser_beam_core.color = Color(1.0, 0.94, 0.72, 0.98)
			laser_beam.offset_top = -14.0
			laser_beam.offset_bottom = 14.0
			laser_beam_core.offset_top = 9.0
			laser_beam_core.offset_bottom = 19.0
			phase_sparks.amount = 16 if q >= 2 else 9
			phase_sparks.visible = vfx_on
			phase_sparks.emitting = vfx_on
		_:
			_set_boss_palette(
				Color(0.08, 0.10, 0.17, 1.0),
				Color(0.62, 0.72, 0.84, 1.0),
				Color(0.05, 0.10, 0.30, 1.0),
				Color(0.00, 0.82, 0.98, 1.0),
				Color(0.84, 0.98, 1.00, 1.0),
				0.78,
				0.75
			)
			core_aura.color = Color(0.00, 0.88, 1.00, 0.65)
			core_aura.amount = 8 if q >= 2 else 4
			core_aura.visible = vfx_on
			core_aura.emitting = vfx_on
			laser_warning_glow.color = Color(0.00, 0.85, 1.00, 0.24)
			laser_warning.color = Color(1.0, 0.55, 0.20, 0.85)
			laser_beam.color = Color(0.05, 0.75, 1.00, 0.92)
			laser_beam_core.color = Color(0.88, 0.98, 1.00, 0.98)
			laser_beam.offset_top = -12.0
			laser_beam.offset_bottom = 12.0
			laser_beam_core.offset_top = 8.0
			laser_beam_core.offset_bottom = 16.0
			phase_sparks.emitting = false


func _set_boss_palette(
	armor_shadow: Color,
	armor_highlight: Color,
	energy_shadow: Color,
	energy_mid: Color,
	energy_highlight: Color,
	armor_blend: float,
	energy_blend: float
) -> void:
	if _boss_material == null:
		return
	_boss_material.set_shader_parameter(&"armor_shadow", armor_shadow)
	_boss_material.set_shader_parameter(&"armor_highlight", armor_highlight)
	_boss_material.set_shader_parameter(&"energy_shadow", energy_shadow)
	_boss_material.set_shader_parameter(&"energy_mid", energy_mid)
	_boss_material.set_shader_parameter(&"energy_highlight", energy_highlight)
	_boss_material.set_shader_parameter(&"armor_blend", armor_blend)
	_boss_material.set_shader_parameter(&"energy_blend", energy_blend)


func _trigger_hit_flash(strength: float, duration: float, color: Color) -> void:
	if _boss_material == null:
		return
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
	var reduced_flash: bool = has_node("/root/SettingsManager") and SettingsManager.reduced_flash
	var effective_strength: float = minf(strength, 0.42) if reduced_flash else strength
	_boss_material.set_shader_parameter(&"flash_color", color)
	_boss_material.set_shader_parameter(&"hit_flash", effective_strength)
	_flash_tween = create_tween()
	_flash_tween.tween_method(
		func(val: float) -> void:
			if _boss_material != null:
				_boss_material.set_shader_parameter(&"hit_flash", val),
		effective_strength,
		0.0,
		duration
	)


func _set_laser_warning_visible(is_visible: bool) -> void:
	_kill_warn_tween()
	laser_warning.visible = is_visible
	laser_warning_glow.visible = is_visible
	if is_visible:
		laser_warning.modulate.a = 1.0
		laser_warning_glow.modulate.a = 1.0
		_warn_tween = create_tween().set_loops()
		_warn_tween.tween_property(laser_warning, "modulate:a", 0.35, 0.08)
		_warn_tween.parallel().tween_property(laser_warning_glow, "modulate:a", 0.15, 0.08)
		_warn_tween.tween_property(laser_warning, "modulate:a", 1.0, 0.08)
		_warn_tween.parallel().tween_property(laser_warning_glow, "modulate:a", 1.0, 0.08)


func _on_visual_effects_changed(_level: int) -> void:
	if current_state == BossState.DEAD or current_state == BossState.DORMANT:
		core_aura.emitting = false
		core_aura.visible = false
		phase_sparks.emitting = false
		phase_sparks.visible = false
		return
	var q: int = _get_vfx_quality()
	var vfx_on: bool = q > 0
	core_aura.amount = (12 if current_phase == Phase.PHASE_3_OVERLOAD else (10 if current_phase == Phase.PHASE_2_ATTACK else 8)) if q >= 2 else 5
	core_aura.visible = vfx_on
	core_aura.emitting = vfx_on
	phase_sparks.amount = 16 if q >= 2 else 9
	var sparks_on: bool = vfx_on and current_phase == Phase.PHASE_3_OVERLOAD
	phase_sparks.visible = sparks_on
	phase_sparks.emitting = sparks_on


func _get_vfx_quality() -> int:
	if has_node("/root/SettingsManager"):
		return clampi(SettingsManager.visual_effects, 0, 2)
	return 2


func _are_vfx_enabled() -> bool:
	return _get_vfx_quality() > 0


func _kill_active_tweens() -> void:
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
	_kill_slam_tween()
	_kill_warn_tween()


func _kill_slam_tween() -> void:
	if _slam_tween and _slam_tween.is_running():
		_slam_tween.kill()


func _kill_warn_tween() -> void:
	if _warn_tween and _warn_tween.is_running():
		_warn_tween.kill()


func _trigger_camera_shake(strength: float, duration: float) -> void:
	GameFeel.trigger_camera_shake(self, strength, duration)


func _on_animation_finished() -> void:
	if animated_sprite.animation == &"hurt":
		_hurt_anim_playing = false
	elif animated_sprite.animation == &"death":
		if _defeat_emitted:
			return
		_defeat_emitted = true
		boss_defeated.emit(score_reward)
		queue_free()


func _try_melee_hit_player(target: Player) -> bool:
	var melee_dmg: int = melee_damage + (4 if current_phase == Phase.PHASE_3_OVERLOAD else 0)
	if target.take_damage(melee_dmg, Vector2(_facing_dir, -0.35)):
		_melee_hit_applied = true
		_play_sfx(&"boss_melee_hit", target.global_position)
		return true
	return false


func _start_laser_loop() -> void:
	if has_node("/root/AudioManager"):
		if AudioManager.start_loop_2d(&"boss_laser_loop", LASER_LOOP_TOKEN, muzzle.global_position):
			_was_laser_loop_active = true


func _stop_laser_loop() -> void:
	if _was_laser_loop_active and has_node("/root/AudioManager"):
		AudioManager.stop_loop_2d(LASER_LOOP_TOKEN)
	_was_laser_loop_active = false


func _play_sfx(sound_id: StringName, world_pos: Vector2) -> void:
	if has_node("/root/AudioManager"):
		AudioManager.play_sfx_at(sound_id, world_pos)
