extends Node

var bgm_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_count: int = 8
var sfx_index: int = 0

var audio_streams: Dictionary = {}

const AUDIO_PATH = "res://assets/audio/"
const SOUND_FILES = {
	"attack": "attack.mp3",
	"bgm": "bgm.mp3",
	"damage": "damage.mp3",
	"dash": "dash.mp3",
	"collect": "data.mp3",
	"death": "death.mp3",
	"fire": "fire.mp3",
	"hit": "hit.mp3",
	"jump": "jump_remote.mp3",
	"trans": "trans.mp3"
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_players()
	_load_audio_streams()

func _setup_audio_players() -> void:
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = &"Master"
	add_child(bgm_player)
	
	for i in range(sfx_count):
		var player = AudioStreamPlayer.new()
		player.bus = &"Master"
		add_child(player)
		sfx_players.append(player)

func _load_audio_streams() -> void:
	for key in SOUND_FILES:
		var file_name = SOUND_FILES[key]
		var path = AUDIO_PATH + file_name
		if ResourceLoader.exists(path):
			var stream = load(path)
			if stream:
				audio_streams[key] = stream

func play_bgm() -> void:
	if audio_streams.has("bgm"):
		bgm_player.stream = audio_streams["bgm"]
		if not bgm_player.playing:
			bgm_player.play()

func stop_bgm() -> void:
	bgm_player.stop()

func play_sfx(sound_name: String, volume_db: float = 0.0) -> void:
	if not audio_streams.has(sound_name):
		return
	
	var player = sfx_players[sfx_index]
	sfx_index = (sfx_index + 1) % sfx_count
	player.stream = audio_streams[sound_name]
	player.volume_db = volume_db
	player.play()
