extends Node2D
class_name PlasmaPistol

## 360-darajali nishonga ega Plasma Pistol qurol tizimi.
## Avtomatik otish (cooldown bilan), qayta o'qlash, Muzzle Flash va Object Pooling ni boshqaradi.

signal ammo_changed(magazine: int, max_magazine: int, reserve: int)
signal reload_started
signal reload_finished
signal fired

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/weapons/projectile.tscn")

@export var weapon_name: String = "PLAZMA TO‘PPONCHA"
@export var damage: int = 18
@export var magazine_capacity: int = 12
@export var reserve_ammo: int = 48
@export var fire_cooldown: float = 0.25
@export var reload_time: float = 1.2
@export var projectile_speed: float = 720.0
@export var pool_initial_size: int = 14
@export var orbit_radius: float = 12.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var muzzle_flash: ColorRect = $Muzzle/MuzzleFlash
@onready var muzzle_fx: Sprite2D = $Muzzle/MuzzleFx
@onready var muzzle_particles: CPUParticles2D = $Muzzle/MuzzleParticles
@onready var cooldown_timer: Timer = $CooldownTimer
@onready var reload_timer: Timer = $ReloadTimer

var current_magazine: int = 12
var current_reserve: int = 48
var _is_reloading: bool = false
var _aim_direction: Vector2 = Vector2.RIGHT
var _pool: Array[Projectile] = []
var _pool_root: Node = null
var _anim_tween: Tween
var _last_empty_sfx_msec: int = -1000
var _fx_serial: int = 0


func _ready() -> void:
	current_magazine = magazine_capacity
	current_reserve = reserve_ammo
	cooldown_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	reload_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	cooldown_timer.wait_time = fire_cooldown
	reload_timer.wait_time = reload_time
	reload_timer.timeout.connect(_on_reload_timer_timeout)
	muzzle_flash.visible = false
	muzzle_fx.visible = false
	ammo_changed.emit(current_magazine, magazine_capacity, current_reserve)


## 360° nishon yo'nalishini o'rnatadi; chapga qaratilganda tasvir teskari bo'lib qolmaydi.
func set_aim_direction(dir: Vector2) -> void:
	if dir.is_zero_approx():
		return
	_aim_direction = dir.normalized()
	rotation = _aim_direction.angle()
	position = _aim_direction * orbit_radius + Vector2(0.0, 2.0)

	var aiming_left: bool = _aim_direction.x < 0.0
	sprite.flip_v = aiming_left
	muzzle.position.y = 3.0 if aiming_left else -3.0


func is_reloading() -> bool:
	return _is_reloading


func try_fire(owner_node: Node) -> bool:
	if _is_reloading or not cooldown_timer.is_stopped():
		return false

	if current_magazine <= 0:
		if current_reserve > 0:
			start_reload()
		else:
			_play_empty_sfx()
		return false

	current_magazine = maxi(0, current_magazine - 1)
	cooldown_timer.start(fire_cooldown)
	ammo_changed.emit(current_magazine, magazine_capacity, current_reserve)

	_spawn_projectile(owner_node)
	_play_shoot_fx()
	fired.emit()

	if current_magazine == 0 and current_reserve > 0:
		start_reload()
	return true


func start_reload() -> void:
	if _is_reloading or current_magazine >= magazine_capacity or current_reserve <= 0:
		return

	_is_reloading = true
	reload_started.emit()
	reload_timer.start(reload_time)
	_play_reload_animation()
	_play_sfx(&"plasma_reload")


func add_ammo(amount: int) -> void:
	if amount <= 0:
		return
	current_reserve = maxi(0, current_reserve + amount)
	ammo_changed.emit(current_magazine, magazine_capacity, current_reserve)


func reset_ammo() -> void:
	_cancel_active_weapon_timers()
	current_magazine = magazine_capacity
	current_reserve = reserve_ammo
	ammo_changed.emit(current_magazine, magazine_capacity, current_reserve)


## Checkpoint Retry da non-farming minimum ammo tiklash (avval zaxiradan magazin to'ldiriladi, yetmasa minimum polga ko'tariladi).
func recover_checkpoint_ammo(min_magazine: int = 12, min_reserve: int = 24) -> void:
	_cancel_active_weapon_timers()
	var target_mag: int = clampi(min_magazine, 0, magazine_capacity)
	var target_res: int = maxi(0, min_reserve)
	var clean_mag: int = clampi(current_magazine, 0, magazine_capacity)
	var clean_res: int = maxi(0, current_reserve)
	var total: int = clean_mag + clean_res
	var min_total: int = target_mag + target_res

	if total <= min_total:
		current_magazine = target_mag
		current_reserve = target_res
	else:
		if clean_mag < target_mag:
			var pull: int = mini(target_mag - clean_mag, clean_res)
			clean_mag += pull
			clean_res -= pull
		current_magazine = clean_mag
		current_reserve = maxi(clean_res, 0)

	ammo_changed.emit(current_magazine, magazine_capacity, current_reserve)


## Boss encounter Retry da anti-farming snapshot + minimum 12/48 zaxira tiklash.
func apply_boss_retry_ammo(snapshot_total: int, min_magazine: int = 12, min_reserve: int = 48) -> void:
	_cancel_active_weapon_timers()
	var target_mag: int = clampi(min_magazine, 0, magazine_capacity)
	var floor_total: int = target_mag + maxi(0, min_reserve)
	var target_total: int = maxi(floor_total, maxi(0, snapshot_total))
	current_magazine = mini(target_mag, target_total)
	current_reserve = maxi(0, target_total - current_magazine)
	ammo_changed.emit(current_magazine, magazine_capacity, current_reserve)


func cancel_reload() -> void:
	_cancel_active_weapon_timers()


func _cancel_active_weapon_timers() -> void:
	_fx_serial += 1
	_is_reloading = false
	reload_timer.stop()
	cooldown_timer.stop()
	if _anim_tween and _anim_tween.is_running():
		_anim_tween.kill()
	sprite.rotation = 0.0
	sprite.position = Vector2.ZERO
	muzzle_flash.visible = false
	muzzle_fx.visible = false


func play_equip_sfx() -> void:
	_play_sfx(&"weapon_equip")


func _on_reload_timer_timeout() -> void:
	if not _is_reloading:
		return
	var needed: int = magazine_capacity - current_magazine
	var loaded: int = mini(needed, current_reserve)
	current_magazine += loaded
	current_reserve = maxi(0, current_reserve - loaded)
	_is_reloading = false
	sprite.rotation = 0.0
	ammo_changed.emit(current_magazine, magazine_capacity, current_reserve)
	reload_finished.emit()
	_play_sfx(&"plasma_reload_complete")


func _spawn_projectile(owner_node: Node) -> void:
	_ensure_pool()
	var proj: Projectile = _acquire_projectile()
	proj.launch(
		muzzle.global_position,
		_aim_direction,
		projectile_speed,
		damage,
		false,
		owner_node,
		true
	)


func _ensure_pool() -> void:
	if _pool_root != null and is_instance_valid(_pool_root):
		return

	var target_parent: Node = get_tree().current_scene
	if target_parent == null:
		target_parent = get_tree().root

	_pool_root = Node.new()
	_pool_root.name = "PlayerProjectilePool"
	target_parent.add_child(_pool_root)

	for i in range(pool_initial_size):
		var proj := PROJECTILE_SCENE.instantiate() as Projectile
		proj.visible = false
		proj.recycle_requested.connect(_on_projectile_recycled)
		_pool_root.add_child(proj)
		_pool.append(proj)


func _acquire_projectile() -> Projectile:
	while not _pool.is_empty():
		var p: Projectile = _pool.pop_back()
		if is_instance_valid(p):
			return p

	var new_proj := PROJECTILE_SCENE.instantiate() as Projectile
	new_proj.recycle_requested.connect(_on_projectile_recycled)
	_pool_root.add_child(new_proj)
	return new_proj


func _on_projectile_recycled(proj: Projectile) -> void:
	if is_instance_valid(proj) and not _pool.has(proj):
		_pool.append(proj)


func _play_shoot_fx() -> void:
	_play_sfx(&"plasma_fire")
	_fx_serial += 1
	var my_serial: int = _fx_serial
	var quality: int = SettingsManager.visual_effects if has_node("/root/SettingsManager") else 2
	var reduced_flash: bool = has_node("/root/SettingsManager") and SettingsManager.reduced_flash

	muzzle_fx.visible = true
	muzzle_fx.frame = 0
	muzzle_fx.modulate = Color(0.25, 0.95, 1.0, 0.55 if reduced_flash else 0.95)
	if not reduced_flash:
		muzzle_flash.visible = true
	else:
		muzzle_flash.visible = false
	muzzle_particles.visible = quality > 0
	if quality > 0:
		muzzle_particles.amount = 8 if quality >= 2 else 5
		muzzle_particles.restart()

	if _anim_tween and _anim_tween.is_running():
		_anim_tween.kill()
	sprite.position = Vector2(-5.0, 0.0)
	_anim_tween = create_tween()
	_anim_tween.tween_property(sprite, "position", Vector2.ZERO, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var tree: SceneTree = get_tree()
	if tree == null:
		return
	await tree.create_timer(0.03, false).timeout
	if my_serial != _fx_serial or not is_instance_valid(self) or not is_instance_valid(muzzle_fx):
		return
	muzzle_flash.visible = false
	muzzle_fx.frame = 2
	await tree.create_timer(0.03, false).timeout
	if my_serial != _fx_serial or not is_instance_valid(self) or not is_instance_valid(muzzle_fx):
		return
	muzzle_fx.visible = false


func _play_empty_sfx() -> void:
	var now_msec: int = Time.get_ticks_msec()
	if (now_msec - _last_empty_sfx_msec) < 240:
		return
	_last_empty_sfx_msec = now_msec
	_play_sfx(&"plasma_empty")
	if not _is_reloading and is_instance_valid(sprite):
		if _anim_tween and _anim_tween.is_running():
			_anim_tween.kill()
		sprite.position = Vector2(-1.5, 0.0)
		_anim_tween = create_tween()
		_anim_tween.tween_property(sprite, "position", Vector2.ZERO, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _play_sfx(sound_id: StringName) -> void:
	if has_node("/root/AudioManager"):
		AudioManager.play_sfx(sound_id)


func _play_reload_animation() -> void:
	_fx_serial += 1
	muzzle_flash.visible = false
	muzzle_fx.visible = false
	if _anim_tween and _anim_tween.is_running():
		_anim_tween.kill()
	sprite.position = Vector2.ZERO
	_anim_tween = create_tween()
	var tilt: float = 0.55 if sprite.flip_v else -0.55
	_anim_tween.tween_property(sprite, "rotation", tilt, 0.2)
	_anim_tween.tween_interval(maxf(0.1, reload_time - 0.4))
	_anim_tween.tween_property(sprite, "rotation", 0.0, 0.2)
