extends Area2D
class_name SecurityGate

## Daraja oxiridagi futuristik Security Gate komponenti.
## Player yetib kelganda gate_reached signalini yuboradi.

signal gate_reached

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var portal_particles: CPUParticles2D = $PortalParticles
@onready var screen_notifier: VisibleOnScreenNotifier2D = get_node_or_null("ScreenNotifier") as VisibleOnScreenNotifier2D

var _triggered: bool = false
var _vfx_enabled: bool = true
var _on_screen: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	animated_sprite.play(&"idle")
	if screen_notifier != null:
		screen_notifier.screen_entered.connect(_on_screen_entered)
		screen_notifier.screen_exited.connect(_on_screen_exited)
		_on_screen = screen_notifier.is_on_screen()
	else:
		_on_screen = true
	if has_node("/root/SettingsManager"):
		SettingsManager.visual_effects_changed.connect(_on_vfx_changed)
		_on_vfx_changed(SettingsManager.visual_effects)
	else:
		_on_vfx_changed(2)


func _on_body_entered(body: Node2D) -> void:
	if _triggered or not (body is Player):
		return
	_triggered = true
	gate_reached.emit()


func _on_vfx_changed(quality: int) -> void:
	_vfx_enabled = quality > 0
	portal_particles.amount = 22 if quality >= 2 else (12 if quality == 1 else 1)
	_sync_portal_particles()


func _on_screen_entered() -> void:
	_on_screen = true
	_sync_portal_particles()


func _on_screen_exited() -> void:
	_on_screen = false
	_sync_portal_particles()


func _sync_portal_particles() -> void:
	var active: bool = _vfx_enabled and _on_screen
	portal_particles.visible = active
	portal_particles.emitting = active
