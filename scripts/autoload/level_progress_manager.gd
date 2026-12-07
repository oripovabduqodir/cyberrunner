extends Node

## O'yin progressi va darajalar ochilishini boshqaruvchi Autoload (LevelProgressManager).
## Ma'lumotlar user://progress.cfg fayliga ConfigFile orqali saqlanadi.

const PROGRESS_PATH: String = "user://progress.cfg"

var unlocked_level: int = 1
var game_completed: bool = false
var best_score: int = 0
var run_score: int = 0
var run_enemies_defeated: int = 0
var _level_scores: Dictionary = {}
var _level_kills: Dictionary = {}
var last_save_error: int = OK


func _ready() -> void:
	load_progress()


func is_level_unlocked(level_index: int) -> bool:
	return level_index <= unlocked_level


func is_game_completed() -> bool:
	return game_completed


func unlock_level(level_index: int) -> void:
	if level_index > unlocked_level:
		unlocked_level = clampi(level_index, 1, 3)
		save_progress()


func mark_game_completed() -> void:
	var changed: bool = not game_completed or unlocked_level < 3
	unlocked_level = 3
	game_completed = true
	if changed or not FileAccess.file_exists(PROGRESS_PATH):
		save_progress()


func start_new_run() -> void:
	run_score = 0
	run_enemies_defeated = 0
	_level_scores.clear()
	_level_kills.clear()


func commit_level_result(level_index: int, level_score: int, level_kills: int) -> void:
	var safe_score: int = maxi(0, level_score)
	var safe_kills: int = maxi(0, level_kills)
	_level_scores[level_index] = maxi(_safe_int(_level_scores.get(level_index, 0), 0), safe_score)
	_level_kills[level_index] = maxi(_safe_int(_level_kills.get(level_index, 0), 0), safe_kills)

	var total_s: int = 0
	var total_k: int = 0
	for k in _level_scores.keys():
		total_s += _safe_int(_level_scores[k], 0)
		total_k += _safe_int(_level_kills.get(k, 0), 0)

	run_score = total_s
	run_enemies_defeated = total_k
	if run_score > best_score:
		best_score = run_score
		save_progress()


func get_total_score() -> int:
	return run_score


func get_best_score() -> int:
	return best_score


func get_total_enemies_defeated() -> int:
	return run_enemies_defeated


func save_progress() -> Error:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_level", unlocked_level)
	config.set_value("progress", "game_completed", game_completed)
	config.set_value("progress", "best_score", best_score)
	var tmp_path: String = PROGRESS_PATH + ".tmp"
	var err: Error = config.save(tmp_path)
	if err == OK:
		var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
		var abs_dst: String = ProjectSettings.globalize_path(PROGRESS_PATH)
		var rename_err: Error = DirAccess.rename_absolute(abs_tmp, abs_dst)
		if rename_err != OK:
			err = config.save(PROGRESS_PATH)
			if FileAccess.file_exists(tmp_path):
				DirAccess.remove_absolute(abs_tmp)
	else:
		err = config.save(PROGRESS_PATH)
	last_save_error = err
	if err != OK:
		push_error("LevelProgressManager: progress.cfg save failed (Error %d)" % err)
	return err


func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(PROGRESS_PATH) != OK:
		unlocked_level = 1
		game_completed = false
		best_score = 0
		return
	unlocked_level = clampi(_safe_int(config.get_value("progress", "unlocked_level", 1), 1), 1, 3)
	game_completed = _safe_bool(config.get_value("progress", "game_completed", false), false)
	best_score = maxi(0, _safe_int(config.get_value("progress", "best_score", 0), 0))


func _safe_int(value: Variant, default_val: int) -> int:
	match typeof(value):
		TYPE_INT:
			return value
		TYPE_FLOAT:
			if is_nan(value) or is_inf(value):
				return default_val
			return int(value)
		TYPE_STRING, TYPE_STRING_NAME:
			var s: String = str(value).strip_edges()
			if s.is_valid_int():
				return s.to_int()
	return default_val


func _safe_bool(value: Variant, default_val: bool) -> bool:
	match typeof(value):
		TYPE_BOOL:
			return value
		TYPE_INT:
			return value != 0
		TYPE_FLOAT:
			if is_nan(value) or is_inf(value):
				return default_val
			return not is_zero_approx(value)
		TYPE_STRING, TYPE_STRING_NAME:
			var s: String = str(value).strip_edges().to_lower()
			if s == "true" or s == "1" or s == "yes":
				return true
			if s == "false" or s == "0" or s == "no":
				return false
	return default_val
