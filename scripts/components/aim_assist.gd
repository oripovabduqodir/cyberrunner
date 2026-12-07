extends Node2D
class_name AimAssist

## Mobil boshqaruv uchun Auto-Aim tizimi (EnemyBase va OmegaXBoss bilan ishlaydi).
## Anti-jitter gisterezis, Line-of-Sight tekshiruvi va vizual Target Indicator ga ega.

@export var enabled: bool = false
@export var max_range: float = 480.0
@export var melee_range: float = 120.0

@onready var los_ray: RayCast2D = $LineOfSightRay
@onready var target_indicator: Node2D = $TargetIndicator

var _locked_target: Node2D = null
var _cached_melee_target: Node2D = null
var _indicator_angle: float = 0.0
var _enemy_cache: Array[Node2D] = []
var _cache_dirty: bool = true
var _cache_refresh_msec: int = -1000
var _last_scan_frame: int = -1
var _last_scan_msec: int = -1000
var _last_scan_origin: Vector2 = Vector2(INF, INF)


func _ready() -> void:
	target_indicator.visible = false
	target_indicator.top_level = true
	los_ray.enabled = false
	set_process(enabled)
	var tree: SceneTree = get_tree()
	if tree != null:
		if not tree.node_added.is_connected(_on_tree_node_changed):
			tree.node_added.connect(_on_tree_node_changed)
		if not tree.node_removed.is_connected(_on_tree_node_changed):
			tree.node_removed.connect(_on_tree_node_changed)


func _exit_tree() -> void:
	var tree: SceneTree = get_tree()
	if tree != null:
		if tree.node_added.is_connected(_on_tree_node_changed):
			tree.node_added.disconnect(_on_tree_node_changed)
		if tree.node_removed.is_connected(_on_tree_node_changed):
			tree.node_removed.disconnect(_on_tree_node_changed)


func _on_tree_node_changed(node: Node) -> void:
	if node is EnemyBase or node is OmegaXBoss:
		_cache_dirty = true


func _process(delta: float) -> void:
	if not enabled or _locked_target == null or not is_instance_valid(_locked_target) or _is_target_dead(_locked_target):
		target_indicator.visible = false
		return

	target_indicator.visible = true
	target_indicator.global_position = _get_target_aim_point(_locked_target)
	_indicator_angle += delta * 2.8
	target_indicator.rotation = _indicator_angle


func set_enabled(is_enabled: bool) -> void:
	enabled = is_enabled
	set_process(enabled)
	if not enabled:
		_locked_target = null
		_cached_melee_target = null
		_last_scan_frame = -1
		target_indicator.visible = false


func get_aim_direction(origin: Vector2, fallback_dir: Vector2) -> Vector2:
	if not enabled:
		return fallback_dir

	_refresh_targets_if_needed(origin)
	if _locked_target != null and is_instance_valid(_locked_target) and not _is_target_dead(_locked_target):
		return (_get_target_aim_point(_locked_target) - origin).normalized()
	return fallback_dir


func get_melee_aim_direction(origin: Vector2, fallback_dir: Vector2) -> Vector2:
	if not enabled:
		return fallback_dir

	_refresh_targets_if_needed(origin)
	if _cached_melee_target != null and is_instance_valid(_cached_melee_target) and not _is_target_dead(_cached_melee_target):
		return (_get_target_aim_point(_cached_melee_target) - origin).normalized()
	return fallback_dir


func _refresh_targets_if_needed(origin: Vector2) -> void:
	var now_msec: int = Time.get_ticks_msec()
	var cur_frame: int = Engine.get_physics_frames()
	var locked_invalid: bool = _locked_target != null and (not is_instance_valid(_locked_target) or _is_target_dead(_locked_target))
	var melee_invalid: bool = _cached_melee_target != null and (not is_instance_valid(_cached_melee_target) or _is_target_dead(_cached_melee_target))
	var moved_far: bool = _last_scan_origin.x == INF or origin.distance_squared_to(_last_scan_origin) > 576.0

	if not _cache_dirty and not locked_invalid and not melee_invalid and not moved_far:
		if cur_frame == _last_scan_frame or (now_msec - _last_scan_msec) < 50:
			return

	_last_scan_frame = cur_frame
	_last_scan_msec = now_msec
	_last_scan_origin = origin
	var candidate_ranged: Node2D = _scan_best_targets(origin, max_range, melee_range)
	_locked_target = _apply_ranged_hysteresis(origin, max_range, candidate_ranged)


func _apply_ranged_hysteresis(origin: Vector2, range_limit: float, candidate: Node2D) -> Node2D:
	var keep_dist_sq: float = INF
	if _locked_target != null and is_instance_valid(_locked_target) and not _is_target_dead(_locked_target):
		var cur_point: Vector2 = _get_target_aim_point(_locked_target)
		var cur_d2: float = origin.distance_squared_to(cur_point)
		if cur_d2 <= (range_limit * 1.12) * (range_limit * 1.12) and _has_line_of_sight(origin, cur_point):
			keep_dist_sq = cur_d2

	if candidate == null:
		return _locked_target if keep_dist_sq < INF else null

	if keep_dist_sq < INF and candidate != _locked_target:
		var cand_d2: float = origin.distance_squared_to(_get_target_aim_point(candidate))
		if cand_d2 > keep_dist_sq * 0.62:
			return _locked_target

	return candidate


func _ensure_enemy_cache(now_msec: int) -> void:
	if not _cache_dirty and (now_msec - _cache_refresh_msec) < 250:
		return
	_cache_dirty = false
	_cache_refresh_msec = now_msec
	_enemy_cache.clear()
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for node in tree.get_nodes_in_group(&"enemies"):
		if node is Node2D and is_instance_valid(node):
			_enemy_cache.append(node as Node2D)


func _scan_best_targets(origin: Vector2, ranged_limit: float, melee_limit: float) -> Node2D:
	_ensure_enemy_cache(Time.get_ticks_msec())
	var best_ranged: Node2D = null
	var best_ranged_d2: float = ranged_limit * ranged_limit
	var best_melee: Node2D = null
	var best_melee_d2: float = melee_limit * melee_limit

	for enemy in _enemy_cache:
		if not is_instance_valid(enemy) or _is_target_dead(enemy):
			continue

		var aim_pt: Vector2 = _get_target_aim_point(enemy)
		var dist_sq: float = origin.distance_squared_to(aim_pt)
		if dist_sq > best_ranged_d2 and dist_sq > best_melee_d2:
			continue

		if not _has_line_of_sight(origin, aim_pt):
			continue

		if dist_sq <= best_ranged_d2:
			best_ranged_d2 = dist_sq
			best_ranged = enemy
		if dist_sq <= best_melee_d2:
			best_melee_d2 = dist_sq
			best_melee = enemy

	_cached_melee_target = best_melee
	return best_ranged


func _is_target_dead(node: Node2D) -> bool:
	if node is EnemyBase:
		var eb := node as EnemyBase
		return eb.current_state == EnemyBase.State.DEAD or eb.health_component.is_dead()
	if node is OmegaXBoss:
		var boss := node as OmegaXBoss
		return boss.current_state == OmegaXBoss.BossState.DORMANT or boss.current_state == OmegaXBoss.BossState.DEAD or boss.health_component.is_dead()
	var hc: Node = node.get_node_or_null("HealthComponent")
	if hc is HealthComponent:
		return (hc as HealthComponent).is_dead()
	return false


func _get_target_aim_point(node: Node2D) -> Vector2:
	if node is OmegaXBoss:
		return node.global_position + Vector2(0.0, -64.0)
	if node is SecurityTurret:
		return node.global_position + Vector2(0.0, -32.0)
	return node.global_position


func _has_line_of_sight(origin: Vector2, target_pos: Vector2) -> bool:
	los_ray.global_position = origin
	los_ray.target_position = los_ray.to_local(target_pos)
	los_ray.force_raycast_update()
	return not los_ray.is_colliding()
