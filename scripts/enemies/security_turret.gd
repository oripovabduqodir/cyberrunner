extends EnemyBase
class_name SecurityTurret

## Bir joyda turuvchi, o'yinchini aniqlab qizil ogohlantirish chirog'i bilan snaryad otuvchi minora.

@export_group("Security Turret")
@export var projectile_speed: float = 420.0
@export var warning_duration: float = 0.48

@onready var muzzle: Marker2D = $Muzzle
@onready var warning_light: ColorRect = $WarningLight

var _is_firing_sequence: bool = false
var _had_target: bool = false


func _init() -> void:
	use_directional_fov = false
	use_offscreen_guard = true
	vertical_activation_margin = 280.0


func _ready() -> void:
	super._ready()
	current_state = State.IDLE
	warning_light.visible = false
	animated_sprite.animation_finished.connect(_on_animation_finished)


func reset_to_checkpoint_state() -> void:
	super.reset_to_checkpoint_state()
	if current_state == State.DEAD:
		return
	_is_firing_sequence = false
	_had_target = false
	warning_light.visible = false
	muzzle.position.x = 24.0 * float(_facing_dir)
	current_state = State.IDLE
	animated_sprite.play(&"idle")


func _physics_process(delta: float) -> void:
	if current_state == State.DEAD:
		return

	if _is_firing_sequence:
		_tick_shared_timers(delta)
		return

	if not _should_step_ai(delta, true):
		return

	_tick_shared_timers(_step_delta)

	if _can_see_player():
		if not _had_target:
			_had_target = true
			_play_sfx_at(&"turret_alert", global_position)
		var dir_x: int = 1 if _player_ref.global_position.x >= global_position.x else -1
		_face_direction(dir_x)
		muzzle.position.x = 24.0 * float(_facing_dir)

		if attack_cooldown_timer.is_stopped() and _has_clear_los_now():
			_start_fire_sequence()
	else:
		_had_target = false
		current_state = State.IDLE
		if animated_sprite.animation != &"idle":
			animated_sprite.play(&"idle")


func _start_fire_sequence() -> void:
	if current_state == State.DEAD:
		return
	var expected_serial: int = _ai_serial
	current_state = State.ATTACK_WINDUP
	_is_firing_sequence = true
	attack_cooldown_timer.start(attack_cooldown)

	warning_light.visible = true
	animated_sprite.play(&"warn")

	var tree: SceneTree = get_tree()
	if tree == null:
		return
	await tree.create_timer(warning_duration, false).timeout
	if expected_serial != _ai_serial or current_state != State.ATTACK_WINDUP or not is_instance_valid(self):
		return

	warning_light.visible = false
	if _ensure_player_ref(0.0) and _can_attack_player_with_los():
		current_state = State.ATTACK
		var dir_x: int = 1 if _player_ref.global_position.x >= global_position.x else -1
		_face_direction(dir_x)
		muzzle.position.x = 24.0 * float(_facing_dir)
		animated_sprite.play(&"fire")
		var aim_dir: Vector2 = (_player_ref.global_position - muzzle.global_position).normalized()
		_play_sfx_at(&"turret_fire", muzzle.global_position)
		_spawn_enemy_projectile(muzzle.global_position, aim_dir, projectile_speed)

	current_state = State.RECOVERY
	await tree.create_timer(0.18, false).timeout
	if expected_serial != _ai_serial or not is_instance_valid(self):
		return
	_is_firing_sequence = false
	if current_state != State.DEAD:
		current_state = State.IDLE
		animated_sprite.play(&"idle")


func _on_animation_finished() -> void:
	if animated_sprite.animation == &"death":
		queue_free()


func _on_damaged(amount: int, knockback_dir: Vector2) -> void:
	super._on_damaged(amount, knockback_dir)
	if current_state != State.DEAD and health_component.current_health > 0:
		_play_sfx_at(&"turret_hurt", global_position)


func _get_hit_impact_type() -> StringName:
	return &"turret_hit"


func _get_death_vfx_type() -> StringName:
	return &"turret"


func _on_died() -> void:
	super._on_died()
	_had_target = false
	_play_sfx_at(&"turret_death", global_position)
	_is_firing_sequence = false
	warning_light.visible = false
	animated_sprite.play(&"death")
