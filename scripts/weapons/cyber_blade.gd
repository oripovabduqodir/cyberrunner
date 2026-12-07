extends Node2D
class_name CyberBlade

## 360-darajali nishonga ega yaqin masofali energiya qilichi (Cyber Blade).
## Right Mouse Button yoki K tugmasi bilan hujum qiladi.

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")

@export var damage: int = 45
@export var attack_cooldown: float = 0.45

@onready var hitbox: Area2D = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var slash_sprite: AnimatedSprite2D = $Hitbox/SlashSprite
@onready var cooldown_timer: Timer = $CooldownTimer

var _aim_direction: Vector2 = Vector2.RIGHT
var _is_attacking: bool = false
var _hit_targets_this_swing: Array[Node] = []
var _hit_sfx_played_this_swing: bool = false
var _hitstop_triggered_this_swing: bool = false
var _melee_ray_query: PhysicsRayQueryParameters2D = null
var _melee_exclude_rids: Array[RID] = []


func _ready() -> void:
	cooldown_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	cooldown_timer.wait_time = attack_cooldown
	hitbox_shape.disabled = true
	slash_sprite.visible = false
	_melee_ray_query = PhysicsRayQueryParameters2D.new()
	_melee_ray_query.collision_mask = 1
	_melee_ray_query.hit_from_inside = false
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	hitbox.area_entered.connect(_on_hitbox_area_entered)
	slash_sprite.animation_finished.connect(_on_slash_finished)


func is_attacking() -> bool:
	return _is_attacking


func cancel_attack() -> void:
	_is_attacking = false
	_hit_targets_this_swing.clear()
	_hit_sfx_played_this_swing = false
	_hitstop_triggered_this_swing = false
	cooldown_timer.stop()
	hitbox_shape.set_deferred("disabled", true)
	slash_sprite.stop()
	slash_sprite.visible = false
	slash_sprite.modulate = Color.WHITE


func set_aim_direction(dir: Vector2) -> void:
	if dir.is_zero_approx():
		return
	_aim_direction = dir.normalized()
	rotation = _aim_direction.angle()
	slash_sprite.flip_v = _aim_direction.x < 0.0
	if absf(_aim_direction.x) > 0.05:
		position.x = -6.0 if _aim_direction.x < 0.0 else 6.0


func try_attack() -> bool:
	if _is_attacking or not cooldown_timer.is_stopped():
		return false

	_is_attacking = true
	_hit_targets_this_swing.clear()
	_hit_sfx_played_this_swing = false
	_hitstop_triggered_this_swing = false
	cooldown_timer.start(attack_cooldown)

	hitbox_shape.set_deferred("disabled", false)
	var reduced_flash: bool = has_node("/root/SettingsManager") and SettingsManager.reduced_flash
	slash_sprite.modulate = Color(0.85, 0.96, 1.0, 0.85 if reduced_flash else 1.0)
	slash_sprite.visible = true
	slash_sprite.play(&"slash")
	if has_node("/root/AudioManager"):
		AudioManager.play_sfx(&"blade_swing")
	return true


func _on_slash_finished() -> void:
	_is_attacking = false
	hitbox_shape.set_deferred("disabled", true)
	slash_sprite.visible = false
	slash_sprite.modulate = Color.WHITE


func _on_hitbox_body_entered(body: Node2D) -> void:
	_apply_hit(body)


func _on_hitbox_area_entered(area: Area2D) -> void:
	var target: Node = area if area.has_method("take_damage") else area.get_parent()
	if target != null:
		_apply_hit(target)


func _apply_hit(target: Node) -> void:
	if not _is_attacking or target == null or not is_instance_valid(target) or target.is_queued_for_deletion():
		return
	if target in _hit_targets_this_swing:
		return
	if not target.has_method("take_damage"):
		return
	if not _has_clear_melee_los(target):
		return

	_hit_targets_this_swing.append(target)
	var res: Variant = target.take_damage(damage, (_aim_direction + Vector2(0.0, -0.2)).normalized())
	var did_hit: bool = res == null or bool(res)
	if did_hit:
		var hit_pos: Vector2 = _get_target_los_point(target as Node2D) if target is Node2D else hitbox.global_position
		GameFeel.trigger_impact(self, hit_pos, _aim_direction, &"blade_hit")
		var reduced_flash: bool = has_node("/root/SettingsManager") and SettingsManager.reduced_flash
		slash_sprite.modulate = Color(1.15, 1.25, 1.35, 1.0) if reduced_flash else Color(1.45, 1.55, 1.65, 1.0)
		if not _hitstop_triggered_this_swing:
			_hitstop_triggered_this_swing = true
			GameFeel.trigger_hitstop(self, 0.035, 0.92)
			GameFeel.trigger_camera_shake(self, 2.8, 0.10)
		if not _hit_sfx_played_this_swing:
			_hit_sfx_played_this_swing = true
			if has_node("/root/AudioManager"):
				AudioManager.play_sfx(&"blade_hit")


func _has_clear_melee_los(target: Node) -> bool:
	if not (target is Node2D):
		return true
	var world_2d: World2D = get_world_2d()
	if world_2d == null:
		return true

	var target_pos: Vector2 = _get_target_los_point(target as Node2D)
	if _melee_ray_query == null:
		_melee_ray_query = PhysicsRayQueryParameters2D.new()
		_melee_ray_query.collision_mask = 1
		_melee_ray_query.hit_from_inside = false
	_melee_ray_query.from = global_position
	_melee_ray_query.to = target_pos
	_melee_exclude_rids.clear()
	var owner_node: Node = get_parent()
	if owner_node is CollisionObject2D:
		_melee_exclude_rids.append((owner_node as CollisionObject2D).get_rid())
	if target is CollisionObject2D:
		_melee_exclude_rids.append((target as CollisionObject2D).get_rid())
	_melee_ray_query.exclude = _melee_exclude_rids

	return world_2d.direct_space_state.intersect_ray(_melee_ray_query).is_empty()


func _get_target_los_point(target_node: Node2D) -> Vector2:
	if target_node.is_in_group(&"boss"):
		return target_node.global_position + Vector2(0.0, -48.0)
	var col_shape: Node = target_node.get_node_or_null("CollisionShape2D")
	if col_shape is Node2D:
		return (col_shape as Node2D).global_position
	return target_node.global_position
