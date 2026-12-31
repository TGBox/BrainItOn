class_name SoundBoard
extends Node

## Plays music and sound effects. The static calls do nothing when no board is running.

const PLAYER_COUNT: int = 10
const MUSIC: AudioStream = preload("res://assets/audio/music.ogg")
const DRAWING: AudioStream = preload("res://assets/audio/draw.wav")
const EFFECTS: Dictionary[StringName, AudioStream] = {
	&"hit": preload("res://assets/audio/hit.wav"),
	&"boing": preload("res://assets/audio/boing.wav"),
	&"plate": preload("res://assets/audio/plate.wav"),
	&"goal": preload("res://assets/audio/goal.wav"),
	&"star": preload("res://assets/audio/star.wav"),
	&"win": preload("res://assets/audio/win.wav"),
	&"click": preload("res://assets/audio/click.wav"),
}

static var _instance: SoundBoard

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _drawing_player: AudioStreamPlayer


static func play(effect: StringName, volume: float = 1.0, pitch: float = 1.0) -> void:
	if is_instance_valid(_instance):
		_instance._play(effect, volume, pitch)


## The pencil noise runs as long as this is true.
static func set_drawing(is_drawing: bool) -> void:
	if is_instance_valid(_instance) and _instance._drawing_player.playing != is_drawing:
		_instance._drawing_player.playing = is_drawing


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_instance = self
	for i: int in PLAYER_COUNT:
		_players.append(_add_player(&"Sfx"))
	_drawing_player = _add_player(&"Sfx")
	var drawing: AudioStreamWAV = DRAWING.duplicate() as AudioStreamWAV
	drawing.loop_mode = AudioStreamWAV.LOOP_FORWARD
	drawing.loop_end = int(drawing.get_length() * drawing.mix_rate)
	_drawing_player.stream = drawing
	_drawing_player.volume_linear = 0.5
	var music_player: AudioStreamPlayer = _add_player(&"Music")
	var music: AudioStreamOggVorbis = MUSIC.duplicate() as AudioStreamOggVorbis
	music.loop = true
	music_player.stream = music
	music_player.play()
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	for player: Node in get_children():
		(player as AudioStreamPlayer).stop()
	if _instance == self:
		_instance = null


func _play(effect: StringName, volume: float, pitch: float) -> void:
	var player: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % PLAYER_COUNT
	player.stream = EFFECTS[effect]
	player.volume_linear = volume
	player.pitch_scale = pitch
	player.play()


func _add_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not (node as BaseButton).pressed.is_connected(_on_button_pressed):
		(node as BaseButton).pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	_play(&"click", 0.7, 1.0)
