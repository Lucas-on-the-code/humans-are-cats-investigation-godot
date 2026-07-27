extends Node

signal miku_response_received(response_text: String)
signal leaderboard_received(entries: Array)
signal error_occurred(error_msg: String)

var server_base_url: String = "http://localhost:3000"
var http_request: HTTPRequest

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.request_completed.connect(_on_request_completed)

func send_miku_chat(prompt: String) -> void:
	var url = server_base_url + "/api/miku/chat"
	var headers = ["Content-Type: application/json"]
	var body = JSON.stringify({"message": prompt})
	
	var err = http_request.request(url, headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		miku_response_received.emit(_get_fallback_miku_response(prompt))

func fetch_leaderboard() -> void:
	var url = server_base_url + "/api/leaderboard"
	http_request.request(url, [], HTTPClient.METHOD_GET)

func submit_score(player_name: String, summary: Dictionary) -> void:
	var url = server_base_url + "/api/leaderboard"
	var headers = ["Content-Type: application/json"]
	var payload = {
		"playerName": player_name,
		"score": summary.get("score", 0),
		"distance": summary.get("distance", 0),
		"evidence": summary.get("evidence", 0),
		"scans": summary.get("scans", 0),
		"nearMisses": summary.get("near_misses", 0),
		"bestCombo": summary.get("best_combo", 0),
		"survivalTime": summary.get("survival_time", 0),
		"title": summary.get("title", "")
	}
	http_request.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))

func _on_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code != 200:
		return
	
	var json_str = body.get_string_from_utf8()
	var json = JSON.new()
	var parse_err = json.parse(json_str)
	if parse_err != OK:
		return
	
	var data = json.get_data()
	if data is Dictionary and data.has("reply"):
		miku_response_received.emit(data["reply"])
	elif data is Array:
		leaderboard_received.emit(data)

func _get_fallback_miku_response(prompt: String) -> String:
	var fallbacks = [
		"你好呀！我是初音未来~ 探索这片城镇时一定要小心那些猫咪居民哦！",
		"歌声与调查并存！想了解 VOCALOID 相关的歌曲或 P 主吗？",
		"加油，“鼠”！把搜集到的证据带回来吧！"
	]
	return fallbacks[randi() % fallbacks.size()]
