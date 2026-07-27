extends CanvasLayer

@onready var hp_bar: ProgressBar = $TopContainer/MarginContainer/HBoxContainer/HPBar
@onready var panic_bar: ProgressBar = $TopContainer/MarginContainer/HBoxContainer/PanicBar
@onready var evidence_label: Label = $TopContainer/MarginContainer/HBoxContainer/EvidenceLabel
@onready var distance_label: Label = $TopContainer/MarginContainer/HBoxContainer/DistanceLabel
@onready var score_label: Label = $TopContainer/MarginContainer/HBoxContainer/ScoreLabel
@onready var combo_label: Label = $TopContainer/MarginContainer/HBoxContainer/ComboLabel

@onready var touch_overlay: Control = $TouchOverlay
@onready var settings_modal: Control = $SettingsModal
@onready var touch_toggle_checkbox: CheckBox = $SettingsModal/Panel/VBox/TouchToggleCheckBox
@onready var lang_option: OptionButton = $SettingsModal/Panel/VBox/LangOption

var player_ref: CharacterBody2D = null

func _ready() -> void:
	GameManager.hp_changed.connect(_on_hp_changed)
	GameManager.panic_changed.connect(_on_panic_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.evidence_changed.connect(_on_evidence_changed)
	GameManager.combo_changed.connect(_on_combo_changed)
	GameManager.touch_controls_toggled.connect(_on_touch_toggled)
	
	touch_overlay.visible = GameManager.show_touch_controls
	settings_modal.hide()
	_setup_lang_options()

func _setup_lang_options() -> void:
	lang_option.clear()
	lang_option.add_item("中文 (zh)")
	lang_option.add_item("English (en)")
	lang_option.add_item("日本語 (ja)")
	lang_option.item_selected.connect(_on_lang_selected)

func _on_lang_selected(idx: int) -> void:
	var codes = ["zh", "en", "ja"]
	if idx >= 0 and idx < codes.size():
		I18n.set_language(codes[idx])

func set_player(player: CharacterBody2D) -> void:
	player_ref = player

func _process(_delta: float) -> void:
	if GameManager.current_state == GameManager.GameState.PLAYING:
		$TopContainer.show()
		var meters = int(GameManager.distance / 100.0)
		distance_label.text = "距离: " + str(meters) + "m"
	else:
		$TopContainer.hide()

func _on_hp_changed(new_hp: float) -> void:
	hp_bar.value = new_hp

func _on_panic_changed(new_panic: float) -> void:
	panic_bar.value = new_panic

func _on_score_changed(new_score: int) -> void:
	score_label.text = "得分: " + str(new_score)

func _on_evidence_changed(count: int) -> void:
	evidence_label.text = "证据: " + str(count) + "/3"

func _on_combo_changed(combo: int, mult: float) -> void:
	combo_label.text = "Combo x" + str(mult)

func _on_touch_toggled(enabled: bool) -> void:
	touch_overlay.visible = enabled

func _on_settings_btn_pressed() -> void:
	touch_toggle_checkbox.button_pressed = GameManager.show_touch_controls
	settings_modal.show()

func _on_settings_close_pressed() -> void:
	settings_modal.hide()

func _on_touch_toggle_check_toggled(button_pressed: bool) -> void:
	GameManager.toggle_touch_controls(button_pressed)

# Touch Button Press Events
func _on_left_btn_down() -> void:
	if player_ref: player_ref.touch_left = true

func _on_left_btn_up() -> void:
	if player_ref: player_ref.touch_left = false

func _on_right_btn_down() -> void:
	if player_ref: player_ref.touch_right = true

func _on_right_btn_up() -> void:
	if player_ref: player_ref.touch_right = false

func _on_jump_btn_pressed() -> void:
	if player_ref: player_ref.touch_jump = true

func _on_dash_btn_pressed() -> void:
	if player_ref: player_ref.touch_dash = true

func _on_scan_btn_pressed() -> void:
	if player_ref: player_ref.touch_scan = true
