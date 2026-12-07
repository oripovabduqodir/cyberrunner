extends Area2D
class_name Projectile

## Player va dushmanlar uchun umumiy energiya snaryadi.
## Object Pooling (recycle_requested) va oddiy queue_free() ni qo'llab-quvvatlaydi.

signal recycle_requested(projectile: Projectile)

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")
const PLAYER_BULLET_TEX: Texture2D = preload("res://assets/weapons/plasma_bullet.png")
const ENEMY_BULLET_TEX: Texture2D = preload("res://assets/weapons/fx/enemy-shot-1.png")

@export var default_lifetime: float = 2.2

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var trail_particles: CPUParticles2D = $TrailParticles
@onready var hit_particles: CPUParticles2D = $HitParticles
@onready var impact_sprite: Sprite2D = $ImpactSprite

var _speed: float = 650.0
var _damage: int = 20
var _direction: Vector2 = Vector2.RIGHT
var _owner_node: Node = null
var _is_active: bool = false
var _is_pooled: bool = false
var _is_enemy_projectile: bool = false
var _is_boss_projectile: bool = false
var _life_timer: float = 0.0
var _hit_dealt: bool = false
var _impact_serial: int = 0
var _ray_query: PhysicsRayQueryParameters2D = null
var _exclude_rids: Array[RID] = []


static func clear_all_active(tree: SceneTree) -> void:
	if tree == null:
		return
	for node in tree.get_nodes_in_group(&"active_projectiles"):
		if is_instance_valid(node) and node is Projectile:
			(node as Projectile).recycle_immediately()


func _ready() -> void:
	_ray_query = PhysicsRayQueryParameters2D.new()
	_ray_query.hit_from_inside = false
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	set_physics_process(false)


func launch(
	spawn_pos: Vector2,
	direction: Vector2,
	speed: float,
	damage: int,
	is_enemy: bool,
	owner_node: Node,
	pooled: bool = false
) -> void:
	global_position = spawn_pos
	_direction = direction.normalized()
	_speed = speed
	_damage = damage
	_owner_node = owner_node
	_is_pooled = pooled
	_is_enemy_projectile = is_enemy
	_is_boss_projectile = owner_node != null and owner_node.is_in_group(&"boss")
	_life_timer = default_lifetime
	_hit_dealt = false
	_impact_serial += 1
	_is_active = true
	_exclude_rids.clear()
	if owner_node != null and is_instance_valid(owner_node) and owner_node is CollisionObject2D:
		_exclude_rids.append((owner_node as CollisionObject2D).get_rid())
	if not is_in_group(&"active_projectiles"):
		add_to_group(&"active_projectiles")

	rotation = _direction.angle()

	# Collision layers:
	# 1: world, 2: player, 3: enemies, 4: player_projectiles (8), 5: enemy_projectiles (16)
	if is_enemy:
		collision_layer = 16
		collision_mask = 3 # world + player
		sprite.texture = ENEMY_BULLET_TEX
		sprite.region_enabled = false
		sprite.scale = Vector2(1.5, 1.5)
		sprite.modulate = Color(1.0, 0.35, 0.45, 1.0)
		impact_sprite.modulate = Color(1.0, 0.35, 0.45, 0.95)
		trail_particles.color = Color(1.0, 0.25, 0.35, 0.7)
		hit_particles.color = Color(1.0, 0.35, 0.2, 0.9)
	else:
		collision_layer = 8
		collision_mask = 5 # world + enemies
		sprite.texture = PLAYER_BULLET_TEX
		sprite.region_enabled = false
		sprite.scale = Vector2(2.6, 2.6)
		sprite.modulate = Color.WHITE
		impact_sprite.modulate = Color(0.25, 0.95, 1.0, 0.95)
		trail_particles.color = Color(0.0, 0.941176, 1.0, 0.7)
		hit_particles.color = Color(0.0, 0.941176, 1.0, 0.95)

	impact_sprite.visible = false
	visible = true
	sprite.visible = true
	collision_shape.set_deferred("disabled", false)
	var quality: int = SettingsManager.visual_effects if has_node("/root/SettingsManager") else 2
	trail_particles.amount = 10 if quality >= 2 else 6
	trail_particles.visible = quality > 0
	trail_particles.emitting = quality > 0
	hit_particles.visible = false
	hit_particles.emitting = false
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if not _is_active:
		return

	if _owner_node != null and not is_instance_valid(_owner_node):
		_owner_node = null

	var next_pos: Vector2 = global_position + _direction * _speed * delta
	var world_2d: World2D = get_world_2d()
	if world_2d != null:
		if _ray_query == null:
			_ray_query = PhysicsRayQueryParameters2D.new()
			_ray_query.hit_from_inside = false
		_ray_query.from = global_position
		_ray_query.to = next_pos
		_ray_query.collision_mask = collision_mask
		_ray_query.exclude = _exclude_rids
		var hit: Dictionary = world_2d.direct_space_state.intersect_ray(_ray_query)
		if not hit.is_empty():
			var collider: Object = hit.get("collider")
			if collider != null and is_instance_valid(collider) and collider is Node2D and _can_collide_with_node(collider as Node2D):
				global_position = hit["position"]
				_apply_damage_once(collider as Node2D)
				_impact(true)
				return

	global_position = next_pos
	_life_timer -= delta
	if _life_timer <= 0.0:
		_impact(false)


func _can_collide_with_node(target: Node2D) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if _owner_node != null and is_instance_valid(_owner_node) and target == _owner_node:
		return false
	if _is_enemy_projectile and (target.is_in_group(&"enemies") or target.is_in_group(&"boss")):
		return false
	if not _is_enemy_projectile and target.is_in_group(&"player"):
		return false
	return true


func _apply_damage_once(target: Node) -> void:
	if _hit_dealt or target == null or not is_instance_valid(target):
		return
	if target.has_method("take_damage"):
		_hit_dealt = true
		target.take_damage(_damage, _direction)


func _on_body_entered(body: Node2D) -> void:
	if not _is_active or not _can_collide_with_node(body):
		return

	_apply_damage_once(body)
	_impact(true)


func _on_area_entered(area: Area2D) -> void:
	if not _is_active or area == null or not is_instance_valid(area):
		return
	if _owner_node != null and is_instance_valid(_owner_node) and area == _owner_node:
		return

	var parent_node: Node = area.get_parent()
	if _owner_node != null and is_instance_valid(_owner_node) and parent_node == _owner_node:
		return

	if area.has_method("take_damage"):
		if not _can_collide_with_node(area):
			return
		_apply_damage_once(area)
		_impact(true)
	elif parent_node != null and is_instance_valid(parent_node) and parent_node is Node2D and parent_node.has_method("take_damage"):
		if not _can_collide_with_node(parent_node as Node2D):
			return
		_apply_damage_once(parent_node)
		_impact(true)


func recycle_immediately() -> void:
	_impact_serial += 1
	_is_active = false
	_hit_dealt = false
	set_physics_process(false)
	collision_shape.set_deferred("disabled", true)
	sprite.visible = false
	impact_sprite.visible = false
	trail_particles.emitting = false
	visible = false
	if is_in_group(&"active_projectiles"):
		remove_from_group(&"active_projectiles")
	if _is_pooled:
		recycle_requested.emit(self)
	else:
		queue_free()


func _impact(show_hit_vfx: bool) -> void:
	if not _is_active:
		return
	_is_active = false
	_impact_serial += 1
	var my_serial: int = _impact_serial
	set_physics_process(false)
	collision_shape.set_deferred("disabled", true)
	sprite.visible = false
	trail_particles.emitting = false
	if is_in_group(&"active_projectiles"):
		remove_from_group(&"active_projectiles")

	if show_hit_vfx and has_node("/root/AudioManager"):
		if not _is_enemy_projectile:
			AudioManager.play_sfx_at(&"plasma_impact", global_position)
		elif _is_boss_projectile:
			AudioManager.play_sfx_at(&"boss_plasma_impact", global_position)
		else:
			AudioManager.play_sfx_at(&"enemy_projectile_impact", global_position)

	if show_hit_vfx:
		var impact_type: StringName = &"boss_plasma" if _is_boss_projectile else (&"plasma_enemy" if _is_enemy_projectile else &"plasma_player")
		GameFeel.trigger_impact(self, global_position, _direction, impact_type)

	var quality: int = SettingsManager.visual_effects if has_node("/root/SettingsManager") else 2
	var reduced_flash: bool = has_node("/root/SettingsManager") and SettingsManager.reduced_flash
	var vfx_on: bool = show_hit_vfx and quality > 0
	var tree: SceneTree = get_tree()
	if show_hit_vfx and tree != null:
		impact_sprite.visible = true
		impact_sprite.modulate.a = 0.65 if reduced_flash else 0.95
		if vfx_on:
			hit_particles.amount = 12 if quality >= 2 else 7
			hit_particles.visible = true
			hit_particles.restart()
		await tree.create_timer(0.1, false).timeout
		if my_serial != _impact_serial or not is_instance_valid(self):
			return
		impact_sprite.visible = false
		if vfx_on:
			await tree.create_timer(0.14, false).timeout
			if my_serial != _impact_serial or not is_instance_valid(self):
				return

	trail_particles.visible = false
	hit_particles.emitting = false
	hit_particles.visible = false
	visible = false
	if _is_pooled:
		recycle_requested.emit(self)
	else:
		queue_free()
