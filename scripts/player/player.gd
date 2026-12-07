extends CharacterBody2D
class_name Player

## CYBER RUNNER bosh qahramonining harakat, fizika, sog'liq, energiya va jang boshqaruvchisi.
## Klaviatura va Android TouchScreenButton (Input Map) bilan mos ishlaydi.

signal player_died

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")

@export_group("Harakat (Movement)")
@export var move_speed: float = 300.0
@export var acceleration: float = 2000.0
@export var deceleration: float = 2400.0
@export var air_acceleration: float = 1400.0
@export var air_deceleration: float = 900.0

@export_group("Sakrash va Gravitatsiya (Jump & Gravity)")
@export var jump_velocity: float = -480.0
@export var double_jump_velocity: float = -440.0
@export var gravity: float = 1250.0
@export var fall_gravity_multiplier: float = 1.35
@export var max_fall_speed: float = 950.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.18

@export_group("Dash va Energiya (Dash & Energy)")
@export var dash_speed: float = 700.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.55
@export var dash_energy_cost: float = 25.0
@export var energy_regen_rate: float = 18.0

@export_group("Jang (Combat)")
@export var knockback_force: Vector2 = Vector2(260.0, -220.0)
@export var knockback_lock_duration: float = 0.12

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var dash_timer: Timer = $DashTimer
@onready var dash_cooldown_timer: Timer = $DashCooldownTimer
@onready var coyote_timer: Timer = $CoyoteTimer
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var dash_trail: CPUParticles2D = $DashTrail
@onready var land_particles: CPUParticles2D = $LandParticles
@onready var health_component: HealthComponent = $HealthComponent
@onready var energy_component: EnergyComponent = $EnergyComponent
@onready var plasma_pistol: PlasmaPistol = $PlasmaPistol
@onready var cyber_blade: CyberBlade = $CyberBlade
@onready var aim_assist: AimAssist = $AimAssist

var _facing_direction: int = 1
var _can_double_jump: bool = true
var _is_dashing: bool = false
var _was_on_floor: bool = false
var _controls_enabled: bool = true
var _vfx_enabled: bool = true
var _knockback_timer: float = 0.0
var _hurt_anim_timer: float = 0.0
var _action_anim_timer: float = 0.0
var _action_anim_name: StringName = &""
var _flash_tween: Tween
var _air_time: float = 0.0
var _peak_fall_speed: float = 0.0
var _footstep_timer: float = 0.0
var _land_sfx_cooldown: float = 0.0
var _prev_global_x: float = 0.0
var _death_sfx_played: bool = false
var _dash_buffered_jump: bool = false
var _dash_ghost_timer: float = 0.0
var _dash_ghost_interval: float = 0.032
var _dash_ghosts_remaining: int = 0
var _suppress_next_land_vfx: bool = false


func _ready() -> void:
	add_to_group(&"player")
	dash_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	dash_cooldown_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	coyote_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	jump_buffer_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	dash_timer.wait_time = dash_duration
	dash_cooldown_timer.wait_time = dash_cooldown
	coyote_timer.wait_time = coyote_time
	jump_buffer_timer.wait_time = jump_buffer_time
	energy_component.regen_rate = energy_regen_rate
	_prev_global_x = global_position.x

	dash_timer.timeout.connect(_on_dash_timer_timeout)
	health_component.damaged.connect(_on_damaged)
	health_component.died.connect(_on_died)
	plasma_pistol.reload_started.connect(_on_pistol_reload_started)
	plasma_pistol.reload_finished.connect(_on_pistol_reload_finished)

	if has_node("/root/SettingsManager"):
		SettingsManager.visual_effects_changed.connect(_on_visual_effects_changed)
		SettingsManager.mobile_settings_changed.connect(_sync_aim_assist_mode)
		_on_visual_effects_changed(SettingsManager.visual_effects)
		_sync_aim_assist_mode()


func _physics_process(delta: float) -> void:
	if health_component.is_dead():
		_apply_gravity(delta)
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		move_and_slide()
		return

	if _knockback_timer > 0.0:
		_knockback_timer = maxf(0.0, _knockback_timer - delta)
	if _hurt_anim_timer > 0.0:
		_hurt_anim_timer = maxf(0.0, _hurt_anim_timer - delta)
	if _action_anim_timer > 0.0:
		_action_anim_timer = maxf(0.0, _action_anim_timer - delta)
	if _land_sfx_cooldown > 0.0:
		_land_sfx_cooldown = maxf(0.0, _land_sfx_cooldown - delta)

	if _controls_enabled and _knockback_timer <= 0.0:
		_update_aim_direction()
		_handle_action_inputs()

	if _is_dashing:
		velocity.x = _facing_direction * dash_speed
		velocity.y = 0.0
		if _dash_ghosts_remaining > 0:
			_dash_ghost_timer -= delta
			if _dash_ghost_timer <= 0.0:
				_dash_ghost_timer = _dash_ghost_interval
				_dash_ghosts_remaining -= 1
				GameFeel.trigger_dash_feedback(self, self, animated_sprite)
	else:
		_apply_gravity(delta)
		if _controls_enabled and _knockback_timer <= 0.0:
			_handle_horizontal_movement(delta)
			_handle_jump()
		elif _knockback_timer <= 0.0:
			velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)

	if not is_on_floor():
		_air_time += delta
		_peak_fall_speed = maxf(_peak_fall_speed, velocity.y)

	_prev_global_x = global_position.x
	_was_on_floor = is_on_floor()
	move_and_slide()
	_update_floor_state()
	_update_footstep_audio(delta)
	_update_animation()
	_update_invincibility_blink()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_clear_input_buffers()
		for act in [&"fire", &"melee_attack", &"reload", &"dash", &"jump", &"move_left", &"move_right"]:
			Input.action_release(act)


func _sync_aim_assist_mode() -> void:
	var use_auto_aim: bool = SettingsManager.is_mobile_controls_active() and SettingsManager.auto_aim
	aim_assist.set_enabled(use_auto_aim)


func _update_aim_direction() -> void:
	var fallback_dir := Vector2(float(_facing_direction), 0.0)
	var aim_dir: Vector2 = fallback_dir
	var melee_dir: Vector2 = fallback_dir

	if SettingsManager.is_mobile_controls_active():
		if has_node("/root/MobileInputManager") and MobileInputManager.has_manual_aim():
			aim_dir = MobileInputManager.get_manual_aim_direction()
			melee_dir = aim_dir
		elif aim_assist.enabled:
			aim_dir = aim_assist.get_aim_direction(global_position, fallback_dir)
			melee_dir = aim_assist.get_melee_aim_direction(global_position, fallback_dir)
	else:
		var mouse_pos: Vector2 = get_global_mouse_position()
		var delta_vec: Vector2 = mouse_pos - global_position
		if delta_vec.length_squared() > 4.0:
			aim_dir = delta_vec.normalized()
			melee_dir = aim_dir

	plasma_pistol.set_aim_direction(aim_dir)
	if is_zero_approx(melee_dir.x):
		cyber_blade.position.x = 6.0 * float(_facing_direction)
	cyber_blade.set_aim_direction(melee_dir)


func _is_pointer_over_ui() -> bool:
	var hovered: Control = get_viewport().gui_get_hovered_control()
	return hovered != null and hovered.mouse_filter == Control.MOUSE_FILTER_STOP


func _handle_action_inputs() -> void:
	if Input.is_action_just_pressed("jump"):
		_queue_jump_buffer()

	if Input.is_action_just_pressed("dash") and not _is_dashing and dash_cooldown_timer.is_stopped():
		if energy_component.spend(dash_energy_cost):
			_start_dash()

	var mobile_active: bool = SettingsManager.is_mobile_controls_active()
	var melee_from_mobile: bool = mobile_active and has_node("/root/MobileInputManager") and MobileInputManager.is_action_pressed(&"melee_attack") and Input.is_action_just_pressed("melee_attack")
	if melee_from_mobile or (Input.is_action_just_pressed("melee_attack") and not _is_pointer_over_ui()):
		if cyber_blade.try_attack():
			_trigger_action_anim(&"melee", 0.22)

	var fire_from_mobile: bool = mobile_active and has_node("/root/MobileInputManager") and MobileInputManager.is_action_pressed(&"fire")
	if not cyber_blade.is_attacking() and (fire_from_mobile or (Input.is_action_pressed("fire") and not _is_pointer_over_ui())):
		if plasma_pistol.try_fire(self):
			GameFeel.trigger_camera_shake(self, 1.4, 0.07)
			_trigger_action_anim(&"shoot", 0.14)

	if Input.is_action_just_pressed("reload"):
		plasma_pistol.start_reload()


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		return

	var active_gravity: float = gravity
	if velocity.y > 0.0:
		active_gravity *= fall_gravity_multiplier

	velocity.y = minf(velocity.y + active_gravity * delta, max_fall_speed)


func _handle_horizontal_movement(delta: float) -> void:
	var input_axis: float = Input.get_axis("move_left", "move_right")

	if not is_zero_approx(input_axis):
		_facing_direction = 1 if input_axis > 0.0 else -1
		animated_sprite.flip_h = _facing_direction < 0
		animated_sprite.offset.x = -12.0 if _facing_direction < 0 else 12.0

		var intensity: float = MobileInputManager.get_horizontal_intensity() if has_node("/root/MobileInputManager") else 1.0
		var accel: float = acceleration if is_on_floor() else air_acceleration
		velocity.x = move_toward(velocity.x, input_axis * move_speed * intensity, accel * delta)
	else:
		if SettingsManager.is_mobile_controls_active() and has_node("/root/MobileInputManager") and MobileInputManager.has_manual_aim():
			var manual_x: float = MobileInputManager.get_manual_aim_direction().x
			if absf(manual_x) > 0.25:
				_facing_direction = 1 if manual_x > 0.0 else -1
				animated_sprite.flip_h = _facing_direction < 0
				animated_sprite.offset.x = -12.0 if _facing_direction < 0 else 12.0
		var decel: float = deceleration if is_on_floor() else air_deceleration
		velocity.x = move_toward(velocity.x, 0.0, decel * delta)


func _queue_jump_buffer() -> void:
	jump_buffer_timer.start(jump_buffer_time)
	if _is_dashing:
		_dash_buffered_jump = true


func _clear_input_buffers() -> void:
	jump_buffer_timer.stop()
	coyote_timer.stop()
	_dash_buffered_jump = false


func _handle_jump() -> void:
	if not jump_buffer_timer.is_stopped():
		if is_on_floor() or not coyote_timer.is_stopped():
			velocity.y = jump_velocity
			jump_buffer_timer.stop()
			coyote_timer.stop()
			_dash_buffered_jump = false
			_can_double_jump = true
			GameFeel.trigger_jump_feedback(self, global_position + Vector2(0.0, 26.0), false)
			_play_sfx(&"player_jump")
			return

		if _can_double_jump:
			velocity.y = double_jump_velocity
			_can_double_jump = false
			jump_buffer_timer.stop()
			_dash_buffered_jump = false
			_trigger_action_anim(&"double_jump", 0.35)
			GameFeel.trigger_jump_feedback(self, global_position + Vector2(0.0, 26.0), true)
			_play_sfx(&"player_double_jump")
			return

	# Qisqa bosilganda sakrash balandligini yumshoq kamaytirish
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.55


func _start_dash() -> void:
	_is_dashing = true
	_dash_buffered_jump = false
	velocity.y = 0.0
	velocity.x = _facing_direction * dash_speed
	dash_timer.start(dash_duration)
	dash_cooldown_timer.start(dash_cooldown)
	health_component.start_dash_invincibility(dash_duration)
	var quality: int = _get_vfx_quality()
	if _vfx_enabled:
		dash_trail.amount = 18 if quality >= 2 else 10
		dash_trail.emitting = true
	_update_animation()
	if quality >= 2:
		_dash_ghost_interval = 0.030
		_dash_ghosts_remaining = 4
		_dash_ghost_timer = _dash_ghost_interval
		GameFeel.trigger_dash_feedback(self, self, animated_sprite)
	elif quality == 1:
		_dash_ghost_interval = 0.050
		_dash_ghosts_remaining = 2
		_dash_ghost_timer = _dash_ghost_interval
		GameFeel.trigger_dash_feedback(self, self, animated_sprite)
	else:
		_dash_ghosts_remaining = 0
		_dash_ghost_timer = 0.0
	_play_sfx(&"player_dash")


func _on_dash_timer_timeout() -> void:
	_is_dashing = false
	_dash_ghosts_remaining = 0
	dash_trail.emitting = false
	health_component.clear_dash_invincibility()
	velocity.x *= 0.5
	if _dash_buffered_jump:
		_dash_buffered_jump = false
		if not health_component.is_dead() and _controls_enabled and _knockback_timer <= 0.0:
			jump_buffer_timer.start(maxf(jump_buffer_timer.time_left, 0.05))


func _update_floor_state() -> void:
	if is_on_floor():
		if not _was_on_floor:
			if _suppress_next_land_vfx:
				_suppress_next_land_vfx = false
			else:
				var quality: int = _get_vfx_quality()
				if _vfx_enabled and (_air_time >= 0.05 or _peak_fall_speed >= 80.0):
					var hard_ratio: float = clampf(remap(_peak_fall_speed, 180.0, 900.0, 0.0, 1.0), 0.0, 1.0)
					var base_amt: int = 10 + int(round(hard_ratio * 6.0)) if quality >= 2 else 6 + int(round(hard_ratio * 4.0))
					land_particles.amount = base_amt
					land_particles.initial_velocity_max = 85.0 + hard_ratio * 55.0
					land_particles.restart()
			if _air_time >= 0.08 and _peak_fall_speed >= 90.0 and _land_sfx_cooldown <= 0.0:
				var vol_offset: float = clampf(remap(_peak_fall_speed, 90.0, 900.0, -5.0, 1.5), -5.0, 1.5)
				_play_sfx(&"player_land", vol_offset)
				_land_sfx_cooldown = 0.14
		else:
			_suppress_next_land_vfx = false
		_air_time = 0.0
		_peak_fall_speed = 0.0
		_can_double_jump = true
		coyote_timer.stop()
		if _action_anim_name == &"double_jump":
			_action_anim_timer = 0.0
	elif _was_on_floor and velocity.y >= 0.0:
		_suppress_next_land_vfx = false
		coyote_timer.start(coyote_time)


func _update_footstep_audio(delta: float) -> void:
	if not is_on_floor() or _is_dashing or not _controls_enabled or health_component.is_dead() or _knockback_timer > 0.0:
		_footstep_timer = minf(_footstep_timer, 0.06)
		return
	var moved_speed_x: float = absf(global_position.x - _prev_global_x) / maxf(delta, 0.0001)
	if absf(get_real_velocity().x) < 35.0 or moved_speed_x < 35.0:
		_footstep_timer = minf(_footstep_timer, 0.06)
		return
	_footstep_timer -= delta
	if _footstep_timer <= 0.0:
		_play_sfx(&"player_footstep")
		GameFeel.trigger_footstep_dust(self, global_position + Vector2(0.0, 26.0), velocity.x)
		_footstep_timer = 0.28


func _play_sfx(sound_id: StringName, volume_offset_db: float = 0.0) -> void:
	if has_node("/root/AudioManager"):
		AudioManager.play_sfx(sound_id, volume_offset_db)


func _on_pistol_reload_started() -> void:
	_update_animation()


func _on_pistol_reload_finished() -> void:
	_update_animation()


func _trigger_action_anim(anim_name: StringName, duration: float) -> void:
	_action_anim_name = anim_name
	_action_anim_timer = duration


func _update_animation() -> void:
	if health_component.is_dead():
		return

	var next_anim: StringName = &"idle"

	# Combat animatsiya ustuvorligi: Death > Hurt > Dash > Melee > Shoot > Reload > DoubleJump > Locomotion
	if _hurt_anim_timer > 0.0 and animated_sprite.sprite_frames.has_animation(&"hurt"):
		next_anim = &"hurt"
	elif _is_dashing:
		next_anim = &"dash"
	elif (cyber_blade.is_attacking() or (_action_anim_name == &"melee" and _action_anim_timer > 0.0)) and animated_sprite.sprite_frames.has_animation(&"melee"):
		next_anim = &"melee"
	elif _action_anim_name == &"shoot" and _action_anim_timer > 0.0 and animated_sprite.sprite_frames.has_animation(&"shoot"):
		next_anim = &"shoot"
	elif plasma_pistol.is_reloading() and animated_sprite.sprite_frames.has_animation(&"reload"):
		next_anim = &"reload"
	elif _action_anim_timer > 0.0 and animated_sprite.sprite_frames.has_animation(_action_anim_name):
		next_anim = _action_anim_name
	elif not is_on_floor():
		next_anim = &"jump" if velocity.y < 0.0 else &"fall"
	elif absf(velocity.x) > 15.0:
		next_anim = &"run"

	if animated_sprite.animation != next_anim:
		animated_sprite.play(next_anim)


func _update_invincibility_blink() -> void:
	if health_component.is_damage_invincible() and not health_component.is_dead():
		animated_sprite.modulate = Color(1.0, 1.0, 1.0, 0.45 if int(Time.get_ticks_msec() / 70) % 2 == 0 else 1.0)
	elif health_component.is_dash_invincible() and not health_component.is_dead():
		animated_sprite.modulate = Color(0.72, 0.96, 1.0, 0.85)
	elif _flash_tween == null or not _flash_tween.is_running():
		if animated_sprite.modulate != Color.WHITE:
			animated_sprite.modulate = Color.WHITE


func _get_vfx_quality() -> int:
	if has_node("/root/SettingsManager"):
		return clampi(SettingsManager.visual_effects, 0, 2)
	return 2


func _on_visual_effects_changed(quality: int) -> void:
	_vfx_enabled = quality > 0
	dash_trail.amount = 18 if quality >= 2 else (10 if quality == 1 else 1)
	land_particles.amount = 10 if quality >= 2 else (6 if quality == 1 else 1)
	dash_trail.visible = _vfx_enabled
	land_particles.visible = _vfx_enabled
	if not _vfx_enabled:
		dash_trail.emitting = false
		land_particles.emitting = false
		_dash_ghosts_remaining = 0


func take_damage(amount: int, knockback_dir: Vector2 = Vector2.ZERO, bypass_dash_invincibility: bool = false) -> bool:
	return health_component.take_damage(amount, knockback_dir, bypass_dash_invincibility)


func heal(amount: int) -> int:
	return health_component.heal(amount)


func restore_energy(amount: float) -> float:
	return energy_component.restore(amount)


func add_ammo(amount: int) -> void:
	plasma_pistol.add_ammo(amount)


func _on_damaged(_amount: int, knockback_dir: Vector2) -> void:
	if _is_dashing:
		_is_dashing = false
		dash_trail.emitting = false
		dash_timer.stop()
		health_component.clear_dash_invincibility()
	_dash_ghosts_remaining = 0
	_clear_input_buffers()

	if health_component.current_health > 0 and not health_component.is_dead():
		_play_sfx(&"player_hurt")

	var push_x: float = knockback_dir.x if not is_zero_approx(knockback_dir.x) else float(-_facing_direction)
	velocity.x = signf(push_x) * knockback_force.x
	velocity.y = knockback_force.y
	_knockback_timer = knockback_lock_duration
	_hurt_anim_timer = 0.22
	_update_animation()

	GameFeel.trigger_hitstop(self, 0.025, 0.90)
	GameFeel.trigger_camera_shake(self, 3.6, 0.13)
	GameFeel.trigger_impact(self, global_position, Vector2(signf(push_x), -0.3).normalized(), &"player_hurt")

	var reduced_flash: bool = has_node("/root/SettingsManager") and SettingsManager.reduced_flash
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
	animated_sprite.modulate = Color(0.95, 0.55, 0.60, 1.0) if reduced_flash else Color(1.0, 0.25, 0.35, 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(animated_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.14 if reduced_flash else 0.18)


func _on_died() -> void:
	if not _death_sfx_played:
		_death_sfx_played = true
		_play_sfx(&"player_death")
	_controls_enabled = false
	_is_dashing = false
	_dash_ghosts_remaining = 0
	_knockback_timer = 0.0
	_hurt_anim_timer = 0.0
	_action_anim_timer = 0.0
	_action_anim_name = &""
	_clear_input_buffers()
	health_component.clear_dash_invincibility()
	dash_timer.stop()
	dash_trail.emitting = false
	land_particles.emitting = false
	GameFeel.clear_transient(self)
	plasma_pistol.cancel_reload()
	plasma_pistol.visible = false
	cyber_blade.cancel_attack()
	if has_node("/root/MobileInputManager"):
		MobileInputManager.release_all_actions()
	if animated_sprite.sprite_frames.has_animation(&"death"):
		animated_sprite.play(&"death")
	else:
		animated_sprite.stop()

	var death_tween: Tween = create_tween()
	death_tween.tween_property(animated_sprite, "modulate", Color(1.0, 0.25, 0.35, 0.9), 0.25)
	if animated_sprite.sprite_frames.has_animation(&"death"):
		await animated_sprite.animation_finished
	else:
		await death_tween.finished

	player_died.emit()


## Daraja yakunlanganda yoki pauzada boshqaruvni vaqtincha to'xtatish.
func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	if not enabled:
		_is_dashing = false
		_dash_ghosts_remaining = 0
		_hurt_anim_timer = 0.0
		_action_anim_timer = 0.0
		_action_anim_name = &""
		_clear_input_buffers()
		health_component.clear_dash_invincibility()
		dash_trail.emitting = false
		dash_timer.stop()
		cyber_blade.cancel_attack()


## Daraja skripti kamera chegaralarini o'rnatishi uchun yordamchi metod.
func set_camera_limits(left: int, top: int, right: int, bottom: int) -> void:
	if camera == null:
		return
	camera.limit_left = left
	camera.limit_top = top
	camera.limit_right = right
	camera.limit_bottom = bottom


## Personajni ko'rsatilgan nuqtaga xavfsiz qaytaradi.
func respawn_at(
	target_position: Vector2,
	restore_vitals: bool = false,
	checkpoint_min_reserve: int = 24
) -> void:
	global_position = target_position
	velocity = Vector2.ZERO
	_is_dashing = false
	_dash_ghosts_remaining = 0
	_suppress_next_land_vfx = true
	_can_double_jump = true
	_knockback_timer = 0.0
	_hurt_anim_timer = 0.0
	_action_anim_timer = 0.0
	_action_anim_name = &""
	_controls_enabled = true
	_air_time = 0.0
	_peak_fall_speed = 0.0
	_footstep_timer = 0.0
	_land_sfx_cooldown = 0.0
	_was_on_floor = false
	_prev_global_x = target_position.x
	_death_sfx_played = false
	_clear_input_buffers()
	health_component.clear_dash_invincibility()
	dash_trail.emitting = false
	land_particles.emitting = false
	dash_timer.stop()
	cyber_blade.cancel_attack()
	GameFeel.clear_transient(self)
	if has_node("/root/MobileInputManager"):
		MobileInputManager.release_all_actions()

	animated_sprite.rotation_degrees = 0.0
	animated_sprite.modulate = Color.WHITE
	plasma_pistol.visible = true

	if restore_vitals:
		Projectile.clear_all_active(get_tree())
		health_component.reset_health()
		energy_component.reset_energy()
		plasma_pistol.recover_checkpoint_ammo(plasma_pistol.magazine_capacity, checkpoint_min_reserve)
		plasma_pistol.play_equip_sfx()
