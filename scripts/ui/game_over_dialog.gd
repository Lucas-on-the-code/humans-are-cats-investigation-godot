extends Control

@onready var summary_label: Label = $Panel/VBox/SummaryLabel
@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var name_input: LineEdit = $Panel/VBox/HBox/NameInput
@onready var submit_btn: Button = $Panel/VBox/HBox/SubmitBtn

var last_summary: Dictionary = {}

func _ready() -> void:
	GameManager.game_over.connect(_on_game_over)
	hide()

func _on_game_over(summary: Dictionary) -> void:
	last_summary = summary
	show()
	title_label.text = "称号: 「" + summary.get("title", "") + "」"
	summary_label.text = "最终得分: " + str(summary.get("score", 0)) + "\n" \
		+ "探索距离: " + str(summary.get("distance", 0)) + "m\n" \
		+ "搜集证据: " + str(summary.get("evidence", 0)) + " 份\n" \
		+ "扫描猫咪: " + str(summary.get("scans", 0)) + " 次\n" \
		+ "最高连击: " + str(summary.get("best_combo", 0)) + " Combo\n" \
		+ "生存时间: " + str(summary.get("survival_time", 0)) + "s"

func _on_submit_btn_pressed() -> void:
	var name_str = name_input.text.strip_edges()
	if name_str.is_empty():
		name_str = "侦探鼠"
	NetworkManager.submit_score(name_str, last_summary)
	submit_btn.disabled = true
	submit_btn.text = "已提交!"

func _on_retry_btn_pressed() -> void:
	hide()
	submit_btn.disabled = false
	submit_btn.text = "提交成绩"
	GameManager.reset_run()
