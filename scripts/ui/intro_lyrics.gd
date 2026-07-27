extends CanvasLayer

signal intro_completed()

@onready var label: RichTextLabel = $Control/Panel/Margin/Label

var lines: Array[String] = [
	">>> 正在建立安全连接...",
	"代号：鼠 (MOUSE)",
	"状态：已潜入树冠区域",
	"--------------------------------",
	"🎮 无尽逃逸模式：",
	"完全手动操纵角色，向右探索越远分数越高。",
	"",
	"🎮 操作指南：",
	"[←/→] 或 [A/D] 移动",
	"[↑/空格] 跳跃 / [↓] 滑行",
	"[Shift/D] 闪现冲刺 (Dash)",
	"[F/J/鼠标左键] 喵喵声波 (探测)",
	"连续收集、擦边闪避、扫描目标会提高连击倍率。",
	"",
	"HP 归零后结算本局分数并进入排行榜。"
]

var current_line_idx: int = 0
var current_char_idx: int = 0
var full_display_text: String = ""
var is_typing: bool = true
var type_timer: float = 0.0

func _ready() -> void:
	show()
	label.text = ""

func _process(delta: float) -> void:
	if not visible:
		return
	
	if is_typing:
		type_timer += delta
		if type_timer >= 0.03:
			type_timer = 0.0
			_type_next_char()

func _type_next_char() -> void:
	if current_line_idx >= lines.size():
		is_typing = false
		return
	
	var current_line = lines[current_line_idx]
	if current_char_idx < current_line.length():
		full_display_text += current_line[current_char_idx]
		current_char_idx += 1
	else:
		full_display_text += "\n"
		current_line_idx += 1
		current_char_idx = 0
	
	label.text = full_display_text

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed):
		_finish_intro()

func _finish_intro() -> void:
	if is_typing:
		label.text = "\n".join(lines)
		is_typing = false
	else:
		hide()
		intro_completed.emit()

func _on_skip_btn_pressed() -> void:
	hide()
	intro_completed.emit()
