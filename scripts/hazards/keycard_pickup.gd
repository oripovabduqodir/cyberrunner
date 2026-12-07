extends Area2D
class_name KeycardPickup

## Xavfsizlik eshiklarini ochish uchun maxsus Keycard obyekti.

signal keycard_collected(keycard_id: String)

@export var keycard_id: String = "lab_alpha"

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _base_y: float = 0.0
var _time: float = 0.0
var _collected: bool = false
var _on_screen: bool = false
var _screen_notifier: VisibleOnScreenNotifier2D = null


func _ready() -> void:
	_base_y = sprite.position.y
	body_entered.connect(_on_body_entered)
	_screen_notifier = VisibleOnScreenNotifier2D.new()
	_screen_notifier.rect = Rect2(-28.0, -28.0, 56.0, 56.0)
	_screen_notifier.screen_entered.connect(_on_screen_entered)
	_screen_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_screen_notifier)
	set_process(false)
	call_deferred(&"_sync_screen_visibility")


func _sync_screen_visibility() -> void:
	if _collected or not is_instance_valid(_screen_notifier):
		return
	_on_screen = _screen_notifier.is_on_screen()
	set_process(_on_screen)


func _on_screen_entered() -> void:
	_on_screen = true
	if not _collected:
		set_process(true)


func _on_screen_exited() -> void:
	_on_screen = false
	set_process(false)


func _process(delta: float) -> void:
	if _collected or not _on_screen:
		set_process(false)
		return
	_time += delta * 3.2
	sprite.position.y = _base_y + sin(_time) * 5.0
	var frame_idx: int = int(_time * 2.5) % 8
	sprite.region_rect = Rect2(frame_idx * 24, 0, 24, 24)


func _on_body_entered(body: Node2D) -> void:
	if _collected or not (body is Player):
		return

	_collected = true
	set_process(false)
	collision_shape.set_deferred("disabled", true)
	keycard_collected.emit(keycard_id)

	var tween: Tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(2.4, 2.4), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(sprite, "modulate:a", 0.0, 0.2)
	await tween.finished
	queue_free()
