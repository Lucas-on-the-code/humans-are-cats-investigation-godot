extends Node

enum GameState { MENU, PLAYING, DIALOG, GAMEOVER }

signal state_changed(new_state: GameState)
signal score_changed(new_score: int)
signal panic_changed(new_panic: float)
signal hp_changed(new_hp: float)
signal evidence_changed(count: int)
signal combo_changed(combo: int, multiplier: float)
signal game_over(summary: Dictionary)
signal touch_controls_toggled(enabled: bool)
signal floating_text_requested(text: String, pos: Vector2, color: Color)

var current_state: GameState = GameState.MENU
var score: int = 0
var distance: float = 0.0
var evidence_collected: int = 0
var scans_count: int = 0
var near_misses: int = 0
var combo: int = 0
var best_combo: int = 0
var multiplier: float = 1.0
var last_combo_time: float = 0.0

var panic: float = 0.0
var max_panic: float = 100.0
var player_hp: float = 100.0
var max_hp: float = 100.0

var show_touch_controls: bool = false
var master_volume: float = 1.0
var sfx_volume: float = 1.0

var run_start_time: float = 0.0

const COMBO_WINDOW: float = 4.5
const PLAYER_MAX_HP: float = 100.0
const TAXI_FREERIDE_BONUS: int = 1800

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func change_state(new_state: GameState) -> void:
	current_state = new_state
	state_changed.emit(new_state)

func reset_run() -> void:
	score = 0
	distance = 0.0
	evidence_collected = 0
	scans_count = 0
	near_misses = 0
	combo = 0
	best_combo = 0
	multiplier = 1.0
	panic = 0.0
	player_hp = PLAYER_MAX_HP
	run_start_time = Time.get_ticks_msec() / 1000.0
	change_state(GameState.PLAYING)

func add_score(base_points: int, _label: String = "", apply_combo: bool = true) -> void:
	var now = Time.get_ticks_msec() / 1000.0
	if apply_combo:
		if now - last_combo_time <= COMBO_WINDOW:
			combo += 1
		else:
			combo = 1
		last_combo_time = now
		best_combo = max(best_combo, combo)
		multiplier = min(5.0, 1.0 + int(combo / 4.0) * 0.25)
	
	var points = int(base_points * multiplier)
	score += points
	score_changed.emit(score)
	combo_changed.emit(combo, multiplier)
	if _label != "":
		floating_text_requested.emit(_label + " +" + str(points), Vector2.ZERO, Color(1.0, 0.9, 0.3))

func add_panic(amount: float) -> void:
	panic = clamp(panic + amount, 0.0, max_panic)
	panic_changed.emit(panic)

func take_damage(amount: float) -> void:
	player_hp = clamp(player_hp - amount, 0.0, max_hp)
	hp_changed.emit(player_hp)
	if player_hp <= 0.0 and current_state == GameState.PLAYING:
		trigger_game_over()

func heal(amount: float) -> void:
	player_hp = clamp(player_hp + amount, 0.0, max_hp)
	hp_changed.emit(player_hp)

func collect_evidence() -> void:
	evidence_collected += 1
	evidence_changed.emit(evidence_collected)
	add_score(200, "EVIDENCE", true)

func toggle_touch_controls(enabled: bool) -> void:
	show_touch_controls = enabled
	touch_controls_toggled.emit(enabled)

func trigger_game_over() -> void:
	change_state(GameState.GAMEOVER)
	var survival_time = int(Time.get_ticks_msec() / 1000.0 - run_start_time)
	var title = "见习侦探"
	if best_combo >= 28:
		title = "狂暴连击"
	elif near_misses >= 8:
		title = "擦弹大师"
	elif distance / 100.0 >= 180:
		title = "长跑高手"
	elif evidence_collected >= 6:
		title = "证据搜集狂"

	var summary = {
		"score": score,
		"distance": int(distance / 100.0),
		"evidence": evidence_collected,
		"scans": scans_count,
		"near_misses": near_misses,
		"best_combo": best_combo,
		"survival_time": survival_time,
		"title": title
	}
	game_over.emit(summary)
