extends Control

@onready var dialog_text: RichTextLabel = $Panel/VBox/DialogText
@onready var input_line: LineEdit = $Panel/VBox/HBox/InputLine
@onready var send_btn: Button = $Panel/VBox/HBox/SendBtn

func _ready() -> void:
	NetworkManager.miku_response_received.connect(_on_miku_response)

func open_chat(initial_message: String) -> void:
	show()
	GameManager.change_state(GameManager.GameState.DIALOG)
	dialog_text.text = "[color=#57d9fb][b]初音未来:[/b][/color] " + initial_message

func _on_send_btn_pressed() -> void:
	var prompt = input_line.text.strip_edges()
	if prompt.is_empty():
		return
	dialog_text.text += "\n[color=#ffffff][b]鼠:[/b][/color] " + prompt
	input_line.text = ""
	dialog_text.text += "\n[color=#57d9fb][i]初音未来思考中...[/i][/color]"
	NetworkManager.send_miku_chat(prompt)

func _on_miku_response(response: String) -> void:
	dialog_text.text += "\n[color=#57d9fb][b]初音未来:[/b][/color] " + response

func _on_close_btn_pressed() -> void:
	hide()
	GameManager.change_state(GameManager.GameState.PLAYING)
