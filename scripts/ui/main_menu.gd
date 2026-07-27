extends CanvasLayer

signal start_investigation_pressed()

@onready var leaderboard_tree: Tree = $Control/Panel/VBox/HBox/LeaderboardBox/Tree
@onready var auth_modal: Control = $Control/AuthModal
@onready var username_input: LineEdit = $Control/AuthModal/Panel/VBox/UsernameInput
@onready var password_input: LineEdit = $Control/AuthModal/Panel/VBox/PasswordInput
@onready var auth_status_label: Label = $Control/AuthModal/Panel/VBox/StatusLabel

func _ready() -> void:
	auth_modal.hide()
	NetworkManager.leaderboard_received.connect(_on_leaderboard_received)
	_setup_tree_columns()
	fetch_leaderboard()

func _setup_tree_columns() -> void:
	leaderboard_tree.columns = 4
	leaderboard_tree.set_column_title(0, "#")
	leaderboard_tree.set_column_title(1, "玩家")
	leaderboard_tree.set_column_title(2, "得分")
	leaderboard_tree.set_column_title(3, "距离")
	leaderboard_tree.set_column_titles_visible(true)

func fetch_leaderboard() -> void:
	NetworkManager.fetch_leaderboard()

func _on_leaderboard_received(entries: Array) -> void:
	leaderboard_tree.clear()
	var root = leaderboard_tree.create_item()
	var rank = 1
	for entry in entries:
		if entry is Dictionary:
			var item = leaderboard_tree.create_item(root)
			item.set_text(0, "#" + str(rank))
			item.set_text(1, str(entry.get("playerName", "探员")))
			item.set_text(2, str(entry.get("score", 0)))
			item.set_text(3, str(entry.get("distance", 0)) + "m")
			rank += 1

func _on_start_btn_pressed() -> void:
	hide()
	start_investigation_pressed.emit()

func _on_refresh_btn_pressed() -> void:
	fetch_leaderboard()

func _on_auth_btn_pressed() -> void:
	auth_modal.show()

func _on_auth_close_pressed() -> void:
	auth_modal.hide()

func _on_login_submit_pressed() -> void:
	var user = username_input.text.strip_edges()
	if user.is_empty():
		auth_status_label.text = "请输入用户名"
		return
	auth_status_label.text = "登录成功: " + user
	await get_tree().create_timer(1.0).timeout
	auth_modal.hide()
