extends Node

## Atmospheric audio manager with region music looping, ambient layer,
## pooled SFX players, and independent bus routing.

var _music_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _current_music := ""
var _streams := {}

const MUSIC_FILES := {
	"menu": "res://assets/audio/music_menu.wav",
	"forgotten": "res://assets/audio/music_forgotten.wav",
	"drowned": "res://assets/audio/music_drowned.wav",
	"cathedral": "res://assets/audio/music_cathedral.wav",
	"crystal": "res://assets/audio/music_crystal.wav",
	"throne": "res://assets/audio/music_throne.wav",
	"boss": "res://assets/audio/music_boss.wav",
}

const SFX_FILES := {
	"jump": "res://assets/audio/sfx_jump.wav",
	"land": "res://assets/audio/sfx_land.wav",
	"attack": "res://assets/audio/sfx_attack.wav",
	"hit": "res://assets/audio/sfx_hit.wav",
	"hurt": "res://assets/audio/sfx_hurt.wav",
	"dash": "res://assets/audio/sfx_dash.wav",
	"slam": "res://assets/audio/sfx_slam.wav",
	"void_pulse": "res://assets/audio/sfx_void_pulse.wav",
	"death": "res://assets/audio/sfx_death.wav",
	"boss_roar": "res://assets/audio/sfx_boss_roar.wav",
	"ui_click": "res://assets/audio/sfx_ui_click.wav",
	"checkpoint": "res://assets/audio/sfx_checkpoint.wav",
	"relic": "res://assets/audio/sfx_relic.wav",
	"ability": "res://assets/audio/sfx_ability.wav",
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = "Ambient"
	add_child(_ambient_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)

	_start_ambient()

func _load_stream(path: String, loop: bool = false) -> AudioStream:
	if _streams.has(path):
		return _streams[path]
	if not ResourceLoader.exists(path):
		return null
	var st := load(path)
	if st is AudioStreamWAV and loop:
		st.loop_mode = AudioStreamWAV.LOOP_FORWARD
		st.loop_end = int(st.get_length() * st.mix_rate)
	_streams[path] = st
	return st

func _start_ambient() -> void:
	var st := _load_stream("res://assets/audio/ambient_cave.wav", true)
	if st:
		_ambient_player.stream = st
		_ambient_player.play()

func play_music(track_key: String) -> void:
	if _current_music == track_key and _music_player.playing:
		return
	var path: String = MUSIC_FILES.get(track_key, "")
	if path.is_empty():
		return
	var st := _load_stream(path, true)
	if st == null:
		return
	_current_music = track_key
	_music_player.stream = st
	_music_player.play()

func play_sfx(sfx_key: String, pitch_jitter: float = 0.06, is_ui: bool = false) -> void:
	var path: String = SFX_FILES.get(sfx_key, "")
	if path.is_empty():
		return
	var st := _load_stream(path, false)
	if st == null:
		return
	var target: AudioStreamPlayer = _sfx_pool[0]
	for p in _sfx_pool:
		if not p.playing:
			target = p
			break
	target.bus = "UI" if is_ui else "SFX"
	target.stream = st
	target.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	target.play()
