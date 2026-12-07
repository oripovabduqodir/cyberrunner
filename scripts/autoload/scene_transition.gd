extends CanvasLayer

## Sahnalar o'rtasida ravon Fade Out / Fade In o'tish tizimi (Autoload: SceneTransition).

const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")

@onready var fade_rect: ColorRect = $FadeRect

var _is_transitioning: bool = false
var _active_tween: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fade_rect.color = Color(0.02, 0.02, 0.05, 0.0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_transitioning() -> bool:
	return _is_transitioning


func fade_in(duration: float = 0.45) -> void:
	if _is_transitioning:
		return
	fade_rect.color.a = 1.0
	if _active_tween and _active_tween.is_running():
		_active_tween.kill()
	_active_tween = create_tween()
	_active_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_active_tween.tween_property(fade_rect, "color:a", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _reset_transient_gameplay_state() -> void:
	if has_node("/root/MobileInputManager"):
		MobileInputManager.release_all_actions()
	for act in [&"fire", &"melee_attack", &"reload", &"dash", &"jump", &"move_left", &"move_right"]:
		Input.action_release(act)
	Projectile.clear_all_active(get_tree())
	GameFeel.reset_all(self)


func change_scene_to_file(scene_path: String, duration: float = 0.3) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	if has_node("/root/MobileInputManager"):
		MobileInputManager.set_transitioning(true)
	if _active_tween and _active_tween.is_running():
		_active_tween.kill()
	get_tree().paused = false
	_reset_transient_gameplay_state()
	if has_node("/root/AudioManager"):
		AudioManager.on_scene_changing(scene_path)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var fade_dur: float = maxf(0.01, duration)
	var out_tween: Tween = create_tween()
	_active_tween = out_tween
	out_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	out_tween.tween_property(fade_rect, "color:a", 1.0, fade_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await out_tween.finished
	if not is_inside_tree():
		_is_transitioning = false
		return

	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneTransition: Failed to load scene '%s' (Error %d)" % [scene_path, err])
	await get_tree().process_frame
	_reset_transient_gameplay_state()

	var in_tween: Tween = create_tween()
	_active_tween = in_tween
	in_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	in_tween.tween_property(fade_rect, "color:a", 0.0, fade_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await in_tween.finished

	_active_tween = null
	fade_rect.color.a = 0.0
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
	if has_node("/root/MobileInputManager"):
		MobileInputManager.set_transitioning(false)
		MobileInputManager.sync_scene_lifecycle(get_tree().current_scene)
